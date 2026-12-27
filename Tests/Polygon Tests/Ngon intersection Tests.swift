import Point
import Polygon
import Ray
import Testing
import Vector

enum `Ngon intersection Tests` {}

extension `Ngon intersection Tests` {
    @Suite
    struct `A ray crosses a triangle where its weights put the point` {
        static let triangle = Polygon<Point<3, Double>>.Ngon<3>(Point(x: 0, y: 0, z: 0), Point(x: 4, y: 0, z: 0), Point(x: 0, y: 4, z: 0))

        static func ray(_ origin: Point<3, Double>, _ direction: Vector<3, Double>) throws -> Ray<Point<3, Double>, Vector<3, Double>> {
            try Ray(origin: origin, direction: direction)
        }

        @Test
        func `The crossing is the origin plus the parameter times the direction, and the weighted vertices`() throws {
            let crossing = try #require(Self.triangle.intersection(with: Self.ray(Point(x: 1, y: 2, z: 5), Vector([0, 0, -2]))))
            #expect(crossing.parameter == 2.5)
            #expect(crossing.weights == Vector([0.25, 0.25, 0.5]))
            let corners = Self.triangle.vertices
            let weighted = (0..<3).map { corners[$0].coordinates.scaled(by: crossing.weights.components[$0]) }.reduce(.zero, +)
            #expect(weighted == Vector([1, 2, 0]))
        }

        @Test
        func `Three vertices make the triangle they name, in order`() {
            #expect(Self.triangle.vertices == [Point(x: 0, y: 0, z: 0), Point(x: 4, y: 0, z: 0), Point(x: 0, y: 4, z: 0)])
        }

        @Test
        func `Either side is crossed, and a ray parallel, outside or pointing away crosses nothing`() throws {
            #expect(Self.triangle.intersection(with: try Self.ray(Point(x: 1, y: 1, z: -3), Vector([0, 0, 1])))?.parameter == 3)
            #expect(Self.triangle.intersection(with: try Self.ray(Point(x: 1, y: 1, z: 1), Vector([1, 0, 0]))) == nil)
            #expect(Self.triangle.intersection(with: try Self.ray(Point(x: 3, y: 3, z: 1), Vector([0, 0, -1]))) == nil)
            #expect(Self.triangle.intersection(with: try Self.ray(Point(x: 1, y: 1, z: 1), Vector([0, 0, 1]))) == nil)
        }

        @Test(arguments: [0, 1, 2], [false, true])
        func `The crossing is the same along each axis and for either order of the vertices`(turns: Int, isReversed: Bool) throws {
            func turned(_ vector: Vector<3, Double>) -> Vector<3, Double> {
                (0..<turns).reduce(vector) { turned, _ in Vector([turned[2], turned[0], turned[1]]) }
            }
            let turnedTriangle = Self.triangle.map { Point(coordinates: turned($0.coordinates)) }
            let triangle = isReversed ? turnedTriangle.reversed : turnedTriangle
            let ray = try Self.ray(Point(coordinates: turned(Vector([1, 2, 5]))), turned(Vector([0, 0, -2])))
            let crossing = try #require(triangle.intersection(with: ray))
            #expect(crossing.parameter == 2.5)
            #expect(crossing.weights == (isReversed ? Vector([0.25, 0.5, 0.25]) : Vector([0.25, 0.25, 0.5])))
        }

        @Test
        func `A ray in the plane of the triangle crosses nothing`() throws {
            #expect(Self.triangle.intersection(with: try Self.ray(Point(x: -1, y: 1, z: 0), Vector([1, 0, 0]))) == nil)
        }

        @Test
        func `A ray through the edge or the corner that triangles share crosses one of them`() throws {
            let ring = (-12...12).map { step in
                let half = Double(step) / 7
                return Point(x: 0.4 * (1 - half * half) / (1 + half * half), y: 0.8 * half / (1 + half * half), z: -0.05)
            }
            let fan = zip(ring, ring.dropFirst()).map { Polygon<Point<3, Double>>.Ngon<3>(Point(x: 0, y: 0, z: 0), $0, $1) }
            for (index, corner) in ring.enumerated().dropFirst().dropLast() {
                for step in 1..<40 {
                    let share = Double(step) / 41
                    for lean in [-0.3, -0.1, 0, 0.07, 0.21] {
                        let direction = Vector([lean * corner.coordinates[0], lean * corner.coordinates[1], -1])
                        let origin = Point(coordinates: corner.coordinates.scaled(by: share) - direction.scaled(by: 1.3))
                        let ray = try Self.ray(origin, direction)
                        #expect(fan.contains { $0.intersection(with: ray) != nil }, "corner \(index), \(share) of the way, lean \(lean)")
                    }
                }
            }
        }
    }
}
