public import Ordinal
public import Segment

public struct Polygon<Point> {
    public let vertices: [Point]

    public init(vertices: [Point]) throws(Error) {
        guard vertices.count >= 3 else { throw .insufficientVertices }
        self.vertices = vertices
    }
}

extension Polygon {
    public var vertexCount: Int { vertices.count }

    /// The edge from the vertex at `position` to the next vertex, the last edge closing back to the first.
    public func edge(at position: Ordinal) -> Segment<Point> {
        let index = Int(bitPattern: position)
        precondition(vertices.indices.contains(index), "Polygon vertex index out of bounds")
        let next = (index + 1) % vertices.count
        return Segment(from: vertices[index], to: vertices[next])
    }

    @available(*, deprecated, message: "rewrite: edge(at: Ordinal(UInt($0)))")
    public func edge(at index: Int) -> Segment<Point> {
        edge(at: Ordinal(UInt(index)))
    }

    public var edges: [Segment<Point>] { vertices.indices.map { edge(at: Ordinal(UInt($0))) } }

    public var reversed: Self {
        Self(validated: [vertices[0]] + vertices.dropFirst().reversed())
    }

    public func map<Result, Failure: Swift::Error>(
        _ transform: (Point) throws(Failure) -> Result
    ) throws(Failure) -> Polygon<Result> {
        var result: [Result] = []
        result.reserveCapacity(vertices.count)
        for vertex in vertices { result.append(try transform(vertex)) }
        return Polygon<Result>(validated: result)
    }
}

extension Polygon: Equatable where Point: Equatable {}
extension Polygon: Hashable where Point: Hashable {}
extension Polygon: Sendable where Point: Sendable {}

extension Polygon {

    public init(_ first: Point, _ second: Point, _ third: Point, _ remaining: Point...) {
        self.vertices = [first, second, third] + remaining
    }

    private init(validated vertices: [Point]) { self.vertices = vertices }
}

#if !hasFeature(Embedded)
    extension Polygon: Encodable where Point: Encodable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(vertices)
        }
    }

    extension Polygon: Decodable where Point: Decodable {
        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let vertices = try container.decode([Point].self)
            do {
                try self.init(vertices: vertices)
            } catch {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "A polygon requires at least three vertices"
                )
            }
        }
    }
#endif
