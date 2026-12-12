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
        let corners = vertices
        let origin = corners[0].coordinates
        let first = corners[1].coordinates - origin
        let second = corners[2].coordinates - origin
        let p = ray.direction.cross(second)
        let determinant = first.dot(p)
        guard determinant != 0 else { return nil }
        let inverse = 1 / determinant
        let offset = ray.origin.coordinates - origin
        let u = offset.dot(p) * inverse
        guard u >= 0, u <= 1 else { return nil }
        let q = offset.cross(first)
        let v = ray.direction.dot(q) * inverse
        guard v >= 0, u + v <= 1 else { return nil }
        let parameter = second.dot(q) * inverse
        guard parameter >= 0 else { return nil }
        return (parameter, Vector([1 - u - v, u, v]))
    }
}
