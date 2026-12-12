#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Polygon
    import Testing

    extension Allocations {
        static let triangle = Polygon<Int>(1, 2, 3)

        @Test
        func `Polygon.init(_:_:_:_:) builds the vertex array it keeps`() {
            Self.record("Polygon.init(_:_:_:_:)", expected: 1) {
                Benchmark.consume(Polygon<Int>(1, 2, 3, 4))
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

    }
#endif
