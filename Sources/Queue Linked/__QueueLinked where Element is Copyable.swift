#if BufferLinked
    public import Buffer_Linked

    extension __QueueLinked
    where
        Element: Copyable,
        S: ~Copyable,
        S: Store.Generational.`Protocol`,
        S.Element == Buffer<Element>.Node<1>
    {

        @inlinable
        public func peek() -> Element? { _buffer.first() }

        @inlinable
        public mutating func drain(
            while predicate: (borrowing Element) -> Bool,
            into body: (consuming Element) -> Void
        ) {
            while let front = peek(), predicate(front) {
                guard let next = dequeue() else { break }
                body(next)
            }
        }

        @inlinable
        public func iterator() -> [Element].Iterator { _buffer.iterator() }
    }
#endif
