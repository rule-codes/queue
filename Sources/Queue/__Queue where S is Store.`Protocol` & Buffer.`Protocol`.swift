import Affine
public import Buffer
public import Index
import Ordinal
public import Store

extension __Queue where S: ~Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    public var count: Index::Index<S.Element>.Count {
        store.count
    }

    @inlinable
    public var isEmpty: Bool { store.isEmpty }

    @inlinable
    public var capacity: Index::Index<S.Element>.Count { store.capacity }

    @inlinable
    public var freeCapacity: Index::Index<S.Element>.Count {
        store.capacity.subtract.saturating(store.count)
    }
}

extension __Queue where S: ~Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    public mutating func dequeue() -> S.Element? {
        guard !isEmpty else { return nil }
        store.unshare()
        return store.move(at: .zero)
    }

    @inlinable
    public func peek<R>(_ body: (borrowing S.Element) -> R) -> R? {
        guard !isEmpty else { return nil }
        return body(store[.zero])
    }

    @inlinable
    public mutating func drain(_ body: (consuming S.Element) -> Void) {
        store.unshare()
        while !isEmpty {
            body(store.move(at: .zero))
        }
    }
}

extension __Queue where S: ~Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    public subscript(_ index: Index::Index<S.Element>) -> S.Element {
        _read {
            precondition(index < count, "Index out of bounds")
            yield store[index]
        }
        _modify {
            precondition(index < count, "Index out of bounds")
            store.unshare()
            yield &store[index]
        }
    }

    @inlinable
    public func withElement<R>(at index: Index::Index<S.Element>, _ body: (borrowing S.Element) -> R) -> R {
        precondition(index < count, "Index out of bounds")
        return body(store[index])
    }
}

extension __Queue where S: ~Copyable, S.Element: Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    public func peek() -> S.Element? {
        guard !isEmpty else { return nil }
        return store[.zero]
    }

    @inlinable
    public func element(at index: Index::Index<S.Element>) -> S.Element? {
        guard index < count else { return nil }
        return store[index]
    }
}

extension __Queue where S: Copyable, S: Store.`Protocol` {

    @inlinable
    public borrowing func clone() -> Self {
        var result = copy self
        result.store.unshare()
        return result
    }
}

extension __Queue where S: ~Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    public func forEach(_ body: (borrowing S.Element) -> Void) {
        var slot: Index::Index<S.Element> = .zero
        let end = count.map(Ordinal.init)
        while slot < end {
            body(store[slot])
            slot = slot.successor.saturating()
        }
    }
}
