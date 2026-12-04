public import Buffer
public import Buffer_Ring
public import Buffer_Shared
public import Index
public import Memory
public import Memory_Allocator
public import Memory_Allocator_Protocol
public import Storage

extension __Queue where S: ~Copyable {

    @inlinable
    public mutating func enqueue<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        _ element: consuming E
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.pushBack(element)
    }

    @inlinable
    public mutating func enqueue<E: ~Copyable>(_ element: consuming E)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.withUnique(consuming: element) { ring, element in
            ring.pushBack(element)
        }
    }

    /// Appends `element` at the back, or hands it back when the queue is full.
    ///
    /// - Returns: `nil` when the element was enqueued; the refused element
    ///   itself when `count` equals `capacity`, so it is never destroyed.
    @inlinable
    public mutating func enqueue<E: ~Copyable>(_ element: consuming E) -> E?
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        store.push.back(element)
    }

    /// Appends `element` at the back, or hands it back when the queue is full.
    ///
    /// - Returns: `nil` when the element was enqueued; the refused element
    ///   itself when `count` equals `capacity`, so it is never destroyed.
    @inlinable
    public mutating func enqueue<E: ~Copyable>(_ element: consuming E) -> E?
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        store.withUnique(consuming: element) { ring, element in
            ring.push.back(element)
        }
    }
}

extension __Queue where S: ~Copyable {

    @inlinable
    public mutating func clear<E: ~Copyable, Resource: Memory.Growable & ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.removeAll()
    }

    @inlinable
    public mutating func clear<E: ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        store.remove.all()
    }

    @inlinable
    public mutating func clear<E>()
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        self.store = .init(
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring(
                minimumCapacity: store.capacity
            )
        )
    }

    @inlinable
    public mutating func clear<E>()
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        self.store = .init(
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded(
                minimumCapacity: store.capacity
            )
        )
    }
}

extension __Queue where S: ~Copyable {

    @inlinable
    public mutating func reserve<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        minimum minimumCapacity: Index::Index<E>.Count
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.reserveCapacity(minimumCapacity)
    }

    @available(*, deprecated, renamed: "reserve(minimum:)")
    @inlinable
    public mutating func reserve<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        _ minimumCapacity: Index::Index<E>.Count
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        reserve(minimum: minimumCapacity)
    }

    @inlinable
    public mutating func reserve<E: ~Copyable>(minimum minimumCapacity: Index::Index<E>.Count)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.withUnique { ring in
            ring.reserveCapacity(minimumCapacity)
        }
    }

    @available(*, deprecated, renamed: "reserve(minimum:)")
    @inlinable
    public mutating func reserve<E: ~Copyable>(_ minimumCapacity: Index::Index<E>.Count)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        reserve(minimum: minimumCapacity)
    }

    @inlinable
    public mutating func compact<E: ~Copyable, Resource: Memory.Growable & ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.compact()
    }

    @inlinable
    public mutating func compact<E: ~Copyable>()
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.withUnique { ring in
            ring.compact()
        }
    }
}

extension __Queue where S: ~Copyable {

    @inlinable
    public func clone<E, Resource: Memory.Growable & ~Copyable>() -> Self
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        Self(store: store.clone())
    }

    @inlinable
    public func clone<E>() -> Self
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        Self(store: store.clone())
    }
}
