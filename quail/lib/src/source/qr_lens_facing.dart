/// Which way a lens faces.
enum QrLensFacing {
  /// Away from the user.
  back,

  /// Towards the user; its preview is usually mirrored.
  front,

  /// An external camera.
  external,
}
