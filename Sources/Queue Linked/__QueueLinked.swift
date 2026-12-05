#if BufferLinked
    public import Buffer_Linked
    public import Index

    extension __QueueLinked where Element: ~Copyable, S: ~Copyable {

        @inlinable
        public init()
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<1>> {
            self.init(
                _buffer: Buffer<S>.Linked<1>(
                    minimumCapacity: Index::Index<Element>.Count(UInt(4))
                )
            )
        }

        @inlinable
        public init(reservingCapacity capacity: Index::Index<Element>.Count)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<1>> {
            precondition(capacity > .zero, "capacity must be positive")
            self.init(_buffer: Buffer<S>.Linked<1>(minimumCapacity: capacity))
        }
    }
#endif
