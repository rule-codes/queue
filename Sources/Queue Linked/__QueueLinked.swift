#if BufferLinked
    public import Buffer_Linked
    public import Index

    extension __QueueLinked where Element: ~Copyable, S: ~Copyable {

        @inlinable
        public init()
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<1>> {
            self.init(_buffer: Buffer<S>.Linked<1>())
        }

        @inlinable
        public init(reservingCapacity capacity: Index::Index<Element>.Count) throws(Buffer<S>.Linked<1>.Error)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Element>.Node<1>> {
            self.init(_buffer: try Buffer<S>.Linked<1>(minimumCapacity: capacity))
        }
    }
#endif
