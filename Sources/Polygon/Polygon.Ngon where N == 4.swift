extension Polygon.Ngon where N == 4 {
    @inlinable
    public var corners: (Point, Point, Point, Point) {
        let vertices = polygon.vertices
        return (vertices[0], vertices[1], vertices[2], vertices[3])
    }
}
