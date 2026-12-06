#if BufferLinked
    public import Buffer_Linked
    public import Index

    extension __QueueLinked
    where
        Element: ~Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<1>
    {

        @inlinable
        public var count: Index::Index<Element>.Count {
            Index::Index<Element>.Count(UInt(_buffer.count))
        }

        @inlinable
        public var isEmpty: Bool { _buffer.isEmpty }

        @inlinable
        public var capacity: Index::Index<Element>.Count {
            Index::Index<Element>.Count(UInt(_buffer.capacity))
        }
    }

    extension __QueueLinked
    where
        Element: ~Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<1>
    {

        @inlinable
        public mutating func enqueue(_ element: consuming Element)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<1>> {
            if _buffer.isFull { _buffer.reserve(minimum: .init(UInt(_buffer.count + 1))) }
            do throws(Buffer<S>.Linked<1>.Error) {
                try _buffer.insert(element, at: .back)
            } catch {
                // swift-linter:disable:next fatal error outside tests
                // REASON: the only error is `capacityExceeded`, and capacity was ensured above.
                fatalError("Queue.Linked.enqueue: insertion failed after capacity ensured: \(error)")
            }
        }

        @inlinable
        public mutating func reserve(minimum minimumCapacity: Index::Index<Element>.Count)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<1>> {
            _buffer.reserve(minimum: .init(UInt(Int(bitPattern: minimumCapacity))))
        }

        @available(*, deprecated, renamed: "reserve(minimum:)")
        @inlinable
        public mutating func reserve(_ minimumCapacity: Index::Index<Element>.Count)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<1>> {
            reserve(minimum: minimumCapacity)
        }
    }

    extension __QueueLinked
    where
        Element: ~Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<1>
    {

        @inlinable
        @discardableResult
        public mutating func dequeue() -> Element? { _buffer.remove(from: .front) }

        @inlinable
        public mutating func removeAll() { _buffer.removeAll() }

        @available(*, deprecated, renamed: "removeAll()")
        @inlinable
        public mutating func clear() { removeAll() }
    }

    extension __QueueLinked
    where
        Element: ~Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<1>
    {

        @inlinable
        public func peek<R>(_ body: (borrowing Element) -> R) -> R? { _buffer.peek(at: .front, body) }

        @inlinable
        public func forEach(_ body: (borrowing Element) -> Void) { _buffer.forEach(body) }
    }
#endif
