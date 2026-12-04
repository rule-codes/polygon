extension Polygon {
    /// A polygon whose vertex count `N` is part of its type, such as a triangle or a quadrilateral.
    public struct Ngon<let N: Int> {
        public let polygon: Polygon<Point>

        public init(vertices: [Point]) throws(Error) {
            guard N >= 3, vertices.count == N else { throw .invalidVertexCount }
            do {
                self.polygon = try Polygon(vertices: vertices)
            } catch { throw .invalidVertexCount }
        }
    }
}

extension Polygon.Ngon {
    public var vertices: [Point] { polygon.vertices }
    public var vertexCount: Int { N }
    public var reversed: Self { Self(validated: polygon.reversed) }

    public func map<Result, Failure: Swift::Error>(
        _ transform: (Point) throws(Failure) -> Result
    ) throws(Failure) -> Polygon<Result>.Ngon<N> {
        Polygon<Result>.Ngon<N>(validated: try polygon.map(transform))
    }
}

extension Polygon.Ngon: Equatable where Point: Equatable {}
extension Polygon.Ngon: Hashable where Point: Hashable {}
extension Polygon.Ngon: Sendable where Point: Sendable {}

#if !hasFeature(Embedded)
    extension Polygon.Ngon: Encodable where Point: Encodable {
        public func encode(to encoder: any Encoder) throws {
            try polygon.encode(to: encoder)
        }
    }
    extension Polygon.Ngon: Decodable where Point: Decodable {
        public init(from decoder: any Decoder) throws {
            let polygon = try Polygon<Point>(from: decoder)
            do { try self.init(polygon) } catch {
                throw DecodingError.dataCorrupted(
                    .init(
                        codingPath: decoder.codingPath,
                        debugDescription: "Expected exactly \(N) vertices and at least three"
                    )
                )
            }
        }
    }
#endif

extension Polygon.Ngon {
    public init(_ polygon: Polygon<Point>) throws(Error) {
        guard N >= 3, polygon.vertexCount == N else { throw .invalidVertexCount }
        self.polygon = polygon
    }

    init(validated polygon: Polygon<Point>) { self.polygon = polygon }
}

@available(*, deprecated, message: "rewrite: Polygon<$1>.Ngon<$0>")
public typealias Ngon<let N: Int, Point> = Polygon<Point>.Ngon<N>
