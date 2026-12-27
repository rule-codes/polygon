public import Vector

extension Polygon.Ngon where N == 4 {
    @inlinable
    public var corners: (Point, Point, Point, Point) {
        (vertex(0), vertex(1), vertex(2), vertex(3))
    }
}
