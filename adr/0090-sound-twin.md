# ADR 0090: Sound twin

Status: Accepted (2026-12-26)

## Context

Feature 57 of the roadmap to 1.0, final round: the payload of a code as
a short sound, played beside the code. It helps when a camera cannot
read the code (glare, a broken camera, a code out of reach) and helps
blind people, who may not find a printed code at all. It must stay pure
Dart, run on the web, and leave playing and recording to the app.

## Decision

- `QrSoundTwin.of(payload)` builds the sound at `sampleRate` (44,100 Hz
  by default) as mono samples from -1 to 1, and `wav()` writes them as a
  16-bit PCM WAV file in memory. quail has no audio plugin and no
  `dart:io`: apps play the WAV with the player they already use and
  record with the recorder they already use; `wavSamples` turns a 16-bit
  WAV recording back into samples.
- The modem is multi-frequency FSK. A 200 ms pilot at 1 kHz comes
  first, then 20 ms symbols, each carrying one byte as two tones played
  together: one of 16 tones 100 Hz apart for the high four bits and one
  for the low four. There are four banks, starting at 1.5, 3.1, 4.7 and
  6.3 kHz (up to 7.8 kHz); even symbols use the first two and odd
  symbols the last two, so the echo of a symbol does not land on the
  tones of the next. The receiver measures each symbol over 10 ms, which
  makes tones 100 Hz apart orthogonal, by the Goertzel algorithm, and
  takes the strongest tone of each bank. Tones fade in and out over 2 ms.
- The bytes sent are eight fixed sync bytes; a header of the payload
  length and the parity count with 4 Reed-Solomon bytes of its own; then
  the payload, its CRC-16 (CCITT-FALSE, as in ADR 0078) and Reed-Solomon
  bytes over both, by default twice a quarter of the payload and CRC
  rounded up, and at least 8, so about one byte in four can be wrong.
  The code is QR's (GF(2^8), polynomial 0x11D, encoder from the
  reference encoder); a new Berlekamp-Massey decoder with Chien search
  and Forney's formula, `rsCorrect`, corrects it. One block of at most
  255 bytes limits a payload to 167 bytes with the default parity.
- `readSoundTwin(samples)` finds the pilot anywhere in the recording
  from the share of each 20 ms window's energy at the pilot's pitch
  within 6% either way; measures the playback speed from the pilot's
  pitch, in steps of 0.05% then 0.005%; resamples the recording to undo
  it, which corrects pitch and timing together; locks the symbol timing
  on the sync bytes, taking the middle of the offsets that score within
  90% of the best because an echo favours late offsets; then reads and
  corrects the header and the payload and checks the CRC. It returns a
  `QrSoundReading` with the bytes, the speed and the bytes corrected, or
  null.
- `QrSoundRoom` simulates a recording for tests and demos: a playback
  speed, a delayed start, reflections of random sign spread over a
  reverberation time and fading by 60 dB over it, and white noise at a
  signal-to-noise ratio measured against the sound's mean power.

## Verification

- Length and payload bit rate at 44.1 kHz with the default parity
  (`dart run tool/sound_twin_study.dart`):

  | Payload bytes | Parity | Seconds | Payload bit/s |
  |---|---|---|---|
  | 1 | 8 | 0.75 | 10.7 |
  | 10 | 8 | 0.93 | 86.0 |
  | 30 | 16 | 1.49 | 161.1 |
  | 60 | 32 | 2.41 | 199.2 |
  | 100 | 52 | 3.61 | 221.6 |
  | 167 | 86 | 5.63 | 237.3 |

  The symbols alone carry 400 bits a second; the pilot, the sync and
  the error correction take the rest. The 30-byte URL
  `https://pub.dev/packages/quail` is 65,709 samples, a 131,462-byte
  WAV file.
- Robustness, from the same script, for that URL, 20 seeded rooms per
  row:
  - White noise across the whole band: decoded 20 of 20 at SNR -5, -8
    and -10 dB, 1 of 20 at -12 dB, none at -14 dB and below.
  - Speed: decoded at 0.94, 0.95, 0.97, 1.03, 1.05 and 1.06, measured
    as exactly those values; not at 0.93 or 1.07, outside the search.
  - Echo, 24 reflections: 20 of 20 over 0.2 s, 19 over 0.4 s, 20 over
    0.6 and 0.8 s, 19 over 1 s and 18 over 1.5 s. Measured over the 20
    rooms, the reflected energy is only 1.8 to 2.8 dB below the direct
    sound, a harsh room. With both banks fixed instead of alternating,
    an earlier run decoded 34 of 40 rooms with reflections over 0.4 s;
    alternating, 39 of 40.
  - Everything at once, a start delayed up to 2 s, speeds from 0.96 to
    1.04 and 24 reflections over 0.4 s: 19 of 20 at SNR 10, 5 and 0 dB,
    17 of 20 at -5 dB.
  - Decoding a 2.29 s recording takes 33.3 ms on the VM on the
    development Mac.
- Tests decode the clean sound and its WAV file read back; noise 8 dB
  above the sound; three echoing rooms; 3% slow and 5% fast playback,
  with the speed measured within 0.001; a start delayed 0.83 s at 2%
  fast with echo and noise as strong as the sound, at 48 kHz; and return
  null for silence and for random noise. `rsCorrect` corrects up to
  eight wrong bytes of 56 with 16 parity bytes in 50 random trials and
  never returns the original data with nine. They pass on the VM and in
  Chrome compiled to JavaScript and to WebAssembly.
- The gallery plays nothing; it draws the waveform of the sound and,
  from a button, of a simulated recording 3% fast, 0.4 s late, with 24
  reflections and noise 5 dB above the sound, and shows the decoded URL,
  speed 1.0303 and one corrected byte.

## Consequences

- Every result above comes from simulated rooms. No real speaker or
  microphone was tested: phone speakers, automatic gain control, noise
  suppression and the codecs of calls and voice recorders can distort or
  remove the tones, and the top bank reaches 7.8 kHz, where small
  speakers lose level.
- At about 160 to 240 bits a second, the sound suits URLs and short
  texts, not files; a payload over 167 bytes is refused.
- The sound is not hidden or protected; anyone nearby can record it. It
  carries a CRC, not a signature.
- quail does not play or record audio. Apps need their own player and
  recorder, and must hand `readSoundTwin` mono samples at the rate they
  were recorded; the reader searches speeds only within 6%.
