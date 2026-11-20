/// A source with a torch.
abstract interface class TorchControl {
  /// Whether the torch is on.
  bool get torchOn;

  /// Turns the torch on or off.
  Future<void> setTorch({required bool on});
}
