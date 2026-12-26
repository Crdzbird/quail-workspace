/// Whether a blot of [radius] modules at ([cx], [cy]) touches a finder
/// pattern or its separator in an [n] module symbol.
bool onFinder(double cx, double cy, double radius, int n) {
  final near = 8 + radius;
  final far = n - 8 - radius;
  return (cx < near && cy < near) ||
      (cx > far && cy < near) ||
      (cx < near && cy > far);
}
