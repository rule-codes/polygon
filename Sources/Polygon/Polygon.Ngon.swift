public import Vector

extension Polygon {
    public struct Ngon<let N: Int> {
        public let polygon: Polygon<Point>

        public init(vertices: [Point]) throws(Error) {
            let polygon: Polygon<Point>
            do throws(Polygon<Point>.Error) {
                polygon = try Polygon(vertices: vertices)
            } catch { throw .invalidVertexCount }
            try self.init(polygon)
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
            let container = try decoder.singleValueContainer()
            let polygon = try container.decode(Polygon<Point>.self)
            do { try self.init(polygon) } catch {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Expected exactly \(N) vertices and at least three"
                )
            }
        }
    }
#endif

extension Polygon.Ngon {
    public init(_ polygon: Polygon<Point>) throws(Error) {
        guard polygon.vertexCount == N else { throw .invalidVertexCount }
        self.polygon = polygon
    }

    @inlinable
    func vertex(_ position: Finite.Ordinal<N>) -> Point {
        polygon.vertices[Int(bitPattern: position.underlying)]
    }

    @usableFromInline
    init(validated polygon: Polygon<Point>) { self.polygon = polygon }
}
