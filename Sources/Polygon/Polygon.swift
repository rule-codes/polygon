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

    @inlinable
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

    @inlinable
    public var edges: [Segment<Point>] {
        var result: [Segment<Point>] = []
        result.reserveCapacity(vertices.count)
        for index in vertices.indices { result.append(edge(at: Ordinal(UInt(index)))) }
        return result
    }

    @inlinable
    public var reversed: Self {
        var result: [Point] = []
        result.reserveCapacity(vertices.count)
        result.append(vertices[0])
        result.append(contentsOf: vertices.dropFirst().reversed())
        return Self(validated: result)
    }

    @inlinable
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

    @inlinable
    public init(_ first: Point, _ second: Point, _ third: Point, _ remaining: Point...) {
        self.init(validated: Self.vertices(first, second, third, remaining))
    }

    @inlinable
    public init(_ first: Point, _ second: Point, _ third: Point, remaining: [Point]) {
        self.init(validated: Self.vertices(first, second, third, remaining))
    }

    @inlinable
    static func vertices(_ first: Point, _ second: Point, _ third: Point, _ remaining: [Point]) -> [Point] {
        var vertices: [Point] = []
        vertices.reserveCapacity(3 + remaining.count)
        vertices.append(first)
        vertices.append(second)
        vertices.append(third)
        vertices.append(contentsOf: remaining)
        return vertices
    }

    @usableFromInline
    init(validated vertices: [Point]) { self.vertices = vertices }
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
