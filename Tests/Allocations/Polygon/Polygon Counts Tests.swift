#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import Point
    import Polygon
    import Ray
    import Testing
    import Vector

    extension Allocations {
        static let triangle = Polygon<Int>(1, 2, 3)
        static let rest = [4, 5]

        @Test
        func `Polygon.init(_:_:_:_:) builds the vertex array it keeps`() {
            Self.record("Polygon.init(_:_:_:_:)", expected: 1) {
                Benchmark.consume(Polygon<Int>(1, 2, 3, 4))
            }
        }

        @Test
        func `Polygon.init(_:_:_:remaining:) builds the vertex array it keeps`() {
            Self.record("Polygon.init(_:_:_:remaining:)", expected: 1) {
                Benchmark.consume(Polygon<Int>(1, 2, 3, remaining: Self.rest))
            }
        }

        @Test
        func `Polygon.reversed builds the vertex array it keeps`() {
            Self.record("Polygon.reversed", expected: 1) {
                Benchmark.consume(Self.triangle.reversed)
            }
        }

        @Test
        func `Polygon.map(_:) builds the vertex array it keeps`() {
            Self.record("Polygon.map(_:)", expected: 1) {
                Benchmark.consume(Self.triangle.map { $0 + 1 })
            }
        }

        @Test
        func `Polygon.edges builds the array it returns`() {
            Self.record("Polygon.edges", expected: 1) {
                Benchmark.consume(Self.triangle.edges)
            }
        }

        @Test
        func `Polygon.Ngon.corners reads the vertices in place`() throws {
            let quadrilateral = try Polygon<Int>.Ngon<4>(vertices: [1, 2, 3, 4])
            Self.record("Polygon.Ngon.corners", expected: 0) {
                Benchmark.consume(quadrilateral.corners)
            }
        }

        @Test
        func `Polygon.Ngon.intersection(with:) stays on the stack`() throws {
            let triangle = Polygon<Point<3, Double>>.Ngon<3>(Point(x: 0, y: 0, z: 0), Point(x: 4, y: 0, z: 0), Point(x: 0, y: 4, z: 0))
            let ray = try Ray(origin: Point(x: 1.0, y: 2.0, z: 5.0), direction: Vector([0.0, 0.0, -2.0]))
            Self.record("Polygon.Ngon.intersection(with:)", expected: 0) {
                Benchmark.consume(triangle.intersection(with: ray))
            }
        }

        @Test
        func `Polygon.Ngon.init(from:) decodes the vertices once`() {
            let decoder = JSONDecoder()
            let data = Data("[1,2,3]".utf8)
            Self.record("Polygon.Ngon.init(from:)", expected: 18) {
                do { Benchmark.consume(try decoder.decode(Polygon<Int>.Ngon<3>.self, from: data)) } catch {}
            }
        }
    }
#endif
