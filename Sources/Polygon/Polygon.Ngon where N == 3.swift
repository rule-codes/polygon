public import Point
public import Ray
public import Vector

extension Polygon.Ngon where N == 3 {
    @inlinable
    public init(_ first: Point, _ second: Point, _ third: Point) {
        self.init(validated: Polygon(validated: [first, second, third]))
    }

    @inlinable
    public func intersection<Scalar: BinaryFloatingPoint>(
        with ray: Ray<Point, Vector<3, Scalar>>
    ) -> (parameter: Scalar, weights: Vector<3, Scalar>)? where Point == Point::Point<3, Scalar> {
        let direction = ray.direction
        let (x, y, z) = (abs(direction[0]), abs(direction[1]), abs(direction[2]))
        let axes: (Finite.Ordinal<3>, Finite.Ordinal<3>, Finite.Ordinal<3>) = z >= x && z >= y ? (0, 1, 2) : y >= x ? (2, 0, 1) : (1, 2, 0)
        let slope = (direction[axes.0] / direction[axes.2], direction[axes.1] / direction[axes.2])
        func seen(_ corner: Point) -> (Scalar, Scalar, depth: Scalar) {
            let from = corner.coordinates - ray.origin.coordinates
            let depth = from[axes.2]
            return (from[axes.0] - slope.0 * depth, from[axes.1] - slope.1 * depth, depth / direction[axes.2])
        }
        let corners = vertices
        let (a, b, c) = (seen(corners[0]), seen(corners[1]), seen(corners[2]))
        let u = c.0 * b.1 - c.1 * b.0
        let v = a.0 * c.1 - a.1 * c.0
        let w = b.0 * a.1 - b.1 * a.0
        guard (u >= 0 && v >= 0 && w >= 0) || (u <= 0 && v <= 0 && w <= 0) else { return nil }
        let whole = u + v + w
        guard whole != 0 else { return nil }
        let parameter = (u * a.depth + v * b.depth + w * c.depth) / whole
        guard parameter >= 0 else { return nil }
        return (parameter, Vector([u / whole, v / whole, w / whole]))
    }
}
