import Foundation
import Polygon
import Testing

enum `Ngon Tests` {}

extension `Ngon Tests` {
    @Suite struct `Fixed count polygon contracts` {
        @Test func `Declared count is preserved by mapping and reversal`() throws {
            let triangle = try Polygon<Int>.Ngon<3>(vertices: [1, 2, 3])
            let mapped: Polygon<String>.Ngon<3> = triangle.map(String.init)
            #expect(mapped.vertices == ["1", "2", "3"])
            #expect(triangle.reversed.vertices == [1, 3, 2])
            #expect(triangle.reversed.reversed == triangle)
            #expect(triangle.vertexCount == 3)
            #expect(triangle.polygon.edges.last == Segment(from: 3, to: 1))
        }

        @Test(arguments: [[], [1], [1, 2], [1, 2, 3, 4]])
        func `Construction rejects mismatched counts`(_ vertices: [Int]) {
            #expect(throws: Polygon<Int>.Ngon<3>.Error.invalidVertexCount) {
                try Polygon<Int>.Ngon<3>(vertices: vertices)
            }
        }

        @Test func `Counts below three cannot instantiate a polygon`() {
            #expect(throws: Polygon<Int>.Ngon<0>.Error.invalidVertexCount) { try Polygon<Int>.Ngon<0>(vertices: []) }
            #expect(throws: Polygon<Int>.Ngon<2>.Error.invalidVertexCount) { try Polygon<Int>.Ngon<2>(vertices: [1, 2]) }
        }

        @Test func `Conversion retains the original polygon representation`() throws {
            let polygon = Polygon(1, 1, 2, 3)
            let quadrilateral = try Polygon<Int>.Ngon<4>(polygon)
            #expect(quadrilateral.polygon == polygon)
            #expect(quadrilateral.corners == (1, 1, 2, 3))
            #expect(Set([quadrilateral, quadrilateral]).count == 1)
            #expect(throws: Polygon<Int>.Ngon<3>.Error.invalidVertexCount) { try Polygon<Int>.Ngon<3>(polygon) }
        }

        @Test func `Mapping preserves the supplied typed failure`() throws {
            enum Failure: Swift.Error { case rejected }
            let triangle = try Polygon<Int>.Ngon<3>(vertices: [1, 2, 3])
            func transform(_ value: Int) throws(Failure) -> String { throw .rejected }
            #expect(throws: Failure.rejected) { try triangle.map(transform) }
        }

        @Test func `Decoding rejects too few and too many vertices`() throws {
            let triangle = try Polygon<Int>.Ngon<3>(vertices: [1, 2, 3])
            #expect(try JSONDecoder().decode(Polygon<Int>.Ngon<3>.self, from: JSONEncoder().encode(triangle)) == triangle)
            for json in ["[]", "[1,2]", "[1,2,3,4]"] {
                #expect(throws: DecodingError.self) {
                    try JSONDecoder().decode(Polygon<Int>.Ngon<3>.self, from: Data(json.utf8))
                }
            }
        }
    }
}
