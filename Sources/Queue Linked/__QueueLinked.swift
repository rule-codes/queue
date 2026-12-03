#if BufferLinked
    public import Buffer_Linked_Primitive
    public import Index

    extension __QueueLinked where Element: ~Copyable, S: ~Copyable {

        @inlinable
        public init()
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Node<Element, 1>> {
            self.init(
                _buffer: Buffer<S>.Linked<1>(
                    minimumCapacity: Index::Index<Element>.Count(UInt(4))
                )
            )
        }

        @inlinable
        public init(reservingCapacity capacity: Index::Index<Element>.Count)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Node<Element, 1>> {
            precondition(capacity > .zero, "capacity must be positive")
            self.init(_buffer: Buffer<S>.Linked<1>(minimumCapacity: capacity))
        }
    }
#endif
