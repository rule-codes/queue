public import Buffer
public import Buffer_Ring
public import Buffer_Sharing
public import Memory
public import Storage

extension __Queue where S: ~Copyable {

    @inlinable
    public mutating func enqueue<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        _ element: consuming E
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.push(element, to: .back)
    }

    @inlinable
    public mutating func enqueue<E: ~Copyable>(_ element: consuming E)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.modify(consuming: element) { ring, element in
            ring.push(element, to: .back)
        }
    }

    @inlinable
    public mutating func enqueue<E: ~Copyable>(_ element: consuming E) -> E?
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        store.push(element, to: .back)
    }

    @inlinable
    public mutating func enqueue<E: ~Copyable>(_ element: consuming E) -> E?
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        store.modify(consuming: element) { ring, element in
            ring.push(element, to: .back)
        }
    }
}

extension __Queue where S: ~Copyable {

    @inlinable
    public mutating func drain<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(into other: inout Self)
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        if other.isEmpty {
            swap(&self.store, &other.store)
            return
        }
        while let element = dequeue() {
            other.enqueue(element)
        }
    }
}

extension __Queue where S: ~Copyable {

    @inlinable
    public mutating func removeAll<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        capacity: Buffer<S>.Retention
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.removeAll()
        if capacity == .released {
            store = Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring()
        }
    }

    @inlinable
    public mutating func removeAll<E: ~Copyable>(capacity: Buffer<S>.Retention)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        store.removeAll()
        if capacity == .released {
            store = .init(minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity(clamping: .zero))
        }
    }

    @inlinable
    public mutating func removeAll<E>(capacity: Buffer<S>.Retention)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        if capacity == .kept, store.isUnique {
            store.modify { ring in
                ring.removeAll()
            }
            return
        }
        self.store = .init(
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring(
                minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity(
                    clamping: capacity == .kept ? store.capacity : .zero
                )
            )
        )
    }

    @inlinable
    public mutating func removeAll<E>(capacity: Buffer<S>.Retention)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        if capacity == .kept, store.isUnique {
            store.modify { ring in
                ring.removeAll()
            }
            return
        }
        self.store = .init(
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded(
                minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity(
                    clamping: capacity == .kept ? store.capacity : .zero
                )
            )
        )
    }
}

extension __Queue where S: ~Copyable {

    @inlinable
    public mutating func reserve<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        minimum minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        store.reserve(minimum: minimumCapacity)
    }

    @inlinable
    public mutating func reserve<E: ~Copyable>(minimum minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        store.modify { ring in
            ring.reserve(minimum: minimumCapacity)
        }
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
        store.modify { ring in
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
