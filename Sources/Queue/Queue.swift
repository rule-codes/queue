public import Buffer
public import Buffer_Ring
public import Buffer_Sharing
public import Memory
public import Storage

@_documentation(visibility: public)
@frozen
public struct __Queue<S: ~Copyable>: ~Copyable {

    @usableFromInline
    package var store: S

    @inlinable
    public init(store: consuming S) {
        self.store = store
    }
}

extension __Queue where S: ~Copyable {
    @inlinable
    public consuming func take() -> S {
        store
    }
}

extension __Queue: Copyable where S: Copyable {}

extension __Queue: Sendable where S: Sendable & ~Copyable {}

extension __Queue where S: ~Copyable {

    @inlinable
    public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
        minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity = .init(clamping: .zero)
    )
    where S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring {
        self.init(store: S(minimumCapacity: minimumCapacity))
    }

    @inlinable
    public init<E: ~Copyable>(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded {
        self.init(store: S(minimumCapacity: capacity))
    }

    @inlinable
    public init<E>(minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity = .init(clamping: .zero))
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        self.init(
            store: .init(
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring(
                    minimumCapacity: minimumCapacity
                )
            )
        )
    }

    @inlinable
    public init<E: ~Copyable>(minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity = .init(clamping: .zero))
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared
    {
        self.init(
            store: .init(
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring(
                    minimumCapacity: minimumCapacity
                )
            )
        )
    }

    @inlinable
    public init<E>(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        self.init(
            store: .init(
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded(
                    minimumCapacity: capacity
                )
            )
        )
    }

    @inlinable
    public init<E: ~Copyable>(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity)
    where
        S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared
    {
        self.init(
            store: .init(
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded(
                    minimumCapacity: capacity
                )
            )
        )
    }
}

extension __Queue: Equatable where S: Equatable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.store == rhs.store
    }
}

extension __Queue: Hashable where S: Hashable {

    @inlinable
    public func hash(into hasher: inout Hasher) {
        store.hash(into: &hasher)
    }
}
