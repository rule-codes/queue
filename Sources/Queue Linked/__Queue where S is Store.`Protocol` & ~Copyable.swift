#if BufferLinked
    public import Buffer_Linked
    public import Queue
    public import Store

    extension __Queue where S: Store.`Protocol` & ~Copyable {

        public typealias Linked =
            __QueueLinked<
                S.Element, Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<S.Element>.Node<1>>
            >
    }
#endif
