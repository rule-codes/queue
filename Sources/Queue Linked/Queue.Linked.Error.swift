#if BufferLinked
    // UNFROZEN: the failures of a linked queue, which gain cases as it grows.
    @_documentation(visibility: public)
    public enum __QueueLinkedError: Swift::Error, Sendable, Equatable {

        case invalidCapacity
    }

    extension __QueueLinked where Element: ~Copyable, S: ~Copyable {

        public typealias Error = __QueueLinkedError
    }
#endif
