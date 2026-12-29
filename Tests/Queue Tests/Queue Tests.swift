import Buffer
import Buffer_Ring
import Buffer_Sharing
import Buffer_Test_Support
import Index
import Memory
import Ordinal
import Queue
import Sequence
import Storage
import Tagged
import Testing

private typealias HeapStorage<E: ~Copyable> =
    Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>

private typealias GrowableRing<E: ~Copyable> = Buffer<HeapStorage<E>>.Ring
private typealias BoundedRing<E: ~Copyable> = Buffer<HeapStorage<E>>.Ring.Bounded

private typealias MoveQueue<E: ~Copyable> = Queue<E>

private typealias CoWQueue<E: ~Copyable> = __Queue<Buffer<GrowableRing<E>>.Shared>

private typealias FixedQueue<E: ~Copyable> = Queue<E>.Bounded

private typealias CoWFixedQueue<E: ~Copyable> = __Queue<Buffer<BoundedRing<E>>.Shared>

enum `Queue Tests` {}

extension `Queue Tests` {
    @Suite
    struct `Queue Column Law Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `Queue Tests`.`Queue Column Law Tests`.Unit {

    @Test
    func `the direct growable-ring column obeys the seam ledger laws`() {
        let violations = Seam.Ledger.violations(
            makeEmpty: { GrowableRing<Int>(minimumCapacity: .init(clamping: 4)) },
            element: { $0 }
        )
        #expect(violations.isEmpty, "\(violations)")
    }

    @Test
    func `the direct bounded-ring column obeys the seam ledger laws`() {
        let violations = Seam.Ledger.violations(
            makeEmpty: { BoundedRing<Int>(minimumCapacity: .init(clamping: 4)) },
            element: { $0 }
        )
        #expect(violations.isEmpty, "\(violations)")
    }

    @Test
    func `the shared growable-ring column obeys the seam ledger laws`() {
        let violations = Seam.Ledger.violations(
            makeEmpty: {
                Buffer<GrowableRing<Int>>.Shared(GrowableRing<Int>(minimumCapacity: .init(clamping: 4)))
            },
            element: { $0 }
        )
        #expect(violations.isEmpty, "\(violations)")
    }

    @Test
    func `the shared bounded-ring column obeys the seam ledger laws`() {
        let violations = Seam.Ledger.violations(
            makeEmpty: { Buffer<BoundedRing<Int>>.Shared(BoundedRing<Int>(minimumCapacity: .init(clamping: 4))) },
            element: { $0 }
        )
        #expect(violations.isEmpty, "\(violations)")
    }
}

extension `Queue Tests` {
    @Suite
    struct `Queue Core Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `Queue Tests`.`Queue Core Tests`.Unit {

    @Test
    func `direct growable queue constructs, enqueues, wraps, and dequeues FIFO`() {
        var q = MoveQueue<Int>(minimumCapacity: .init(clamping: 4))
        let isEmpty = q.isEmpty
        #expect(isEmpty)
        q.enqueue(1)
        q.enqueue(2)
        q.enqueue(3)
        q.enqueue(4)
        let a = q.dequeue()
        let b = q.dequeue()
        #expect(a == 1)
        #expect(b == 2)
        q.enqueue(5)
        q.enqueue(6)
        let n = q.count
        #expect(n == Index<Int>.Count(4))
        var seen: [Int] = []
        q.drain { seen.append($0) }
        #expect(seen == [3, 4, 5, 6])
        let emptyAfter = q.isEmpty
        #expect(emptyAfter)
        let fromEmpty = q.dequeue()
        #expect(fromEmpty == nil)
    }

    @Test
    func `peek at an empty queue answers nil and calls nothing`() {
        let q = MoveQueue<Int>(minimumCapacity: .init(clamping: 4))
        let front = q.peek()
        #expect(front == nil)
        var called = false
        let lent: Void? = q.peek { _ in called = true }
        #expect(lent == nil)
        #expect(!called)
    }

    @Test
    func `removeAll keeps the slots of a fixed queue and releases those of a growing one`() {
        var fixed = FixedQueue<Int>(capacity: .init(clamping: 2))
        _ = fixed.enqueue(1)
        fixed.removeAll(capacity: .kept)
        let fixedEmpty = fixed.isEmpty
        let fixedSlots = fixed.capacity
        #expect(fixedEmpty)
        #expect(fixedSlots == Index<Int>.Count(2))

        var growing = MoveQueue<Int>(minimumCapacity: .init(clamping: 4))
        growing.enqueue(1)
        growing.removeAll(capacity: .released)
        let growingEmpty = growing.isEmpty
        let growingSlots = growing.capacity
        #expect(growingEmpty)
        #expect(growingSlots == .zero)
    }

    @Test
    func `growth past the initial capacity preserves order`() {
        var q = MoveQueue<Int>(minimumCapacity: .init(clamping: 2))
        q.enqueue(1)
        q.enqueue(2)
        q.enqueue(3)
        let capacityOK = q.capacity >= Index<Int>.Count(3)
        #expect(capacityOK)
        var seen: [Int] = []
        q.drain { seen.append($0) }
        #expect(seen == [1, 2, 3])
    }

    @Test
    func `peek and element read without removing, and answer nil past the end`() {
        var q = MoveQueue<Int>(minimumCapacity: .init(clamping: 4))
        q.enqueue(10)
        q.enqueue(20)
        let front = q.peek()
        #expect(front == 10)
        let doubled = q.peek { $0 * 2 }
        #expect(doubled == 20)
        let opt = q.element(at: 1)
        #expect(opt == 20)
        let beyond = q.element(at: 2)
        #expect(beyond == nil)
        let n = q.count
        #expect(n == Index<Int>.Count(2))
        let viaClosure = q.withElement(at: 0) { $0 + 1 }
        #expect(viaClosure == 11)
        let pastTheEnd = q.withElement(at: 2) { $0 + 1 }
        #expect(pastTheEnd == nil)
    }

    @Test
    func `an element changes in place, and past the end nothing does`() {
        var q = MoveQueue<Int>(minimumCapacity: .init(clamping: 4))
        q.enqueue(10)
        q.enqueue(20)
        let old = q.withElement(mutatingAt: 1) { element in
            defer { element = 25 }
            return element
        }
        #expect(old == 20)
        var called = false
        let pastTheEnd: Void? = q.withElement(mutatingAt: 2) { _ in called = true }
        #expect(pastTheEnd == nil)
        #expect(!called)
        var seen: [Int] = []
        q.drain { seen.append($0) }
        #expect(seen == [10, 25])
    }

    @Test
    func `the bounded column carries the fixed-capacity contract (the former Queue,Fixed)`() {
        var q = FixedQueue<Int>(capacity: .init(clamping: 2))
        let first = q.enqueue(1)
        #expect(first == nil)
        let second = q.enqueue(2)
        #expect(second == nil)
        let isFull = q.freeCapacity == Index<Int>.Count(0)
        #expect(isFull)
        let refused = q.enqueue(3)
        #expect(refused == 3)
        let a = q.dequeue()
        #expect(a == 1)
        let accepted = q.enqueue(3)
        #expect(accepted == nil)
        var seen: [Int] = []
        q.drain { seen.append($0) }
        #expect(seen == [2, 3])
    }

    @Test
    func `clear empties; keepingCapacity preserves slots on the growable column`() {
        var q = MoveQueue<Int>(minimumCapacity: .init(clamping: 4))
        q.enqueue(1)
        q.enqueue(2)
        q.removeAll(capacity: .kept)
        let isEmpty = q.isEmpty
        #expect(isEmpty)
        let kept = q.capacity >= Index<Int>.Count(4)
        #expect(kept)
        q.enqueue(7)
        let front = q.peek()
        #expect(front == 7)
    }

    @Test
    func `reserve and compact reshape the growable column`() {
        var q = MoveQueue<Int>(minimumCapacity: .init(clamping: 1))
        q.enqueue(1)
        q.reserve(minimum: .init(clamping: 8))
        let grown = q.capacity >= Index<Int>.Count(8)
        #expect(grown)
        q.compact()
        let exact = q.capacity
        #expect(exact == Index<Int>.Count(1))
        let kept = q.peek()
        #expect(kept == 1)
    }

    @Test
    func `pinned clone detaches the direct columns`() {
        var q = MoveQueue<Int>(minimumCapacity: .init(clamping: 2))
        q.enqueue(4)
        q.enqueue(5)
        var c = q.clone()
        _ = c.dequeue()
        let mine = q.peek()
        let theirs = c.peek()
        #expect(mine == 4)
        #expect(theirs == 5)

        var f = FixedQueue<Int>(capacity: .init(clamping: 2))
        _ = f.enqueue(9)
        let fc = f.clone()
        let fcFront = fc.peek()
        #expect(fcFront == 9)
        let fcCap = fc.capacity
        #expect(fcCap == f.capacity)
    }
}

extension `Queue Tests` {
    @Suite
    struct `Queue CoW Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `Queue Tests`.`Queue CoW Tests`.Unit {

    @Test
    func `removeAll empties a queue that shares no storage and keeps or releases its slots as asked`() {
        var kept = CoWQueue<Int>(minimumCapacity: .init(clamping: 4))
        kept.enqueue(1)
        kept.removeAll(capacity: .kept)
        let keptEmpty = kept.isEmpty
        let keptSlots = kept.capacity >= Index<Int>.Count(4)
        #expect(keptEmpty)
        #expect(keptSlots)

        var released = FixedQueue<Int>(capacity: .init(clamping: 2))
        _ = released.enqueue(1)
        released.removeAll(capacity: .released)
        let releasedEmpty = released.isEmpty
        let releasedSlots = released.capacity
        #expect(releasedEmpty)
        #expect(releasedSlots == .zero)
    }

    @Test
    func `removeAll on a copied queue leaves the sibling as it was`() {
        var queue = CoWQueue<Int>(minimumCapacity: .init(clamping: 4))
        queue.enqueue(1)
        let sibling = queue
        let slots: Index<Int>.Count = queue.capacity
        queue.removeAll(capacity: .kept)
        let empty = queue.isEmpty
        let kept: Index<Int>.Count = queue.capacity
        let siblingFront: Int? = sibling.peek()
        #expect(empty)
        #expect(kept == slots)
        #expect(siblingFront == 1)
    }

    @Test
    func `removeAll on a copied fixed queue keeps its slots and leaves the sibling as it was`() {
        var queue = CoWFixedQueue<Int>(capacity: .init(clamping: 2))
        _ = queue.enqueue(1)
        let sibling = queue
        queue.removeAll(capacity: .kept)
        let empty = queue.isEmpty
        let kept: Index<Int>.Count = queue.capacity
        let siblingFront: Int? = sibling.peek()
        #expect(empty)
        #expect(kept == Index<Int>.Count(2))
        #expect(siblingFront == 1)
    }

    @Test
    func `removeAll releases the slots of a queue that shares no storage when asked`() {
        var growing = CoWQueue<Int>(minimumCapacity: .init(clamping: 4))
        growing.enqueue(1)
        growing.removeAll(capacity: .released)
        let growingSlots: Index<Int>.Count = growing.capacity
        #expect(growingSlots == .zero)

        var fixed = CoWFixedQueue<Int>(capacity: .init(clamping: 2))
        _ = fixed.enqueue(1)
        fixed.removeAll(capacity: .released)
        let fixedSlots: Index<Int>.Count = fixed.capacity
        #expect(fixedSlots == .zero)
    }

    @Test
    func `removeAll keeps the slots of a fixed queue that shares no storage`() {
        var fixed = CoWFixedQueue<Int>(capacity: .init(clamping: 2))
        _ = fixed.enqueue(1)
        fixed.removeAll(capacity: .kept)
        let empty = fixed.isEmpty
        let slots: Index<Int>.Count = fixed.capacity
        #expect(empty)
        #expect(slots == Index<Int>.Count(2))
    }

    @Test
    func `drain empties a copied queue and leaves the sibling as it was`() {
        var queue = CoWQueue<Int>(minimumCapacity: .init(clamping: 4))
        queue.enqueue(1)
        queue.enqueue(2)
        let sibling = queue
        var seen: [Int] = []
        queue.drain { seen.append($0) }
        let left: Index<Int>.Count = sibling.count
        let siblingFront: Int? = sibling.peek()
        #expect(seen == [1, 2])
        #expect(left == Index<Int>.Count(2))
        #expect(siblingFront == 1)
    }

    @Test
    func `a clone shares no storage with the queue it was made from`() {
        var queue = CoWQueue<Int>(minimumCapacity: .init(clamping: 4))
        queue.enqueue(1)
        var clone = queue.clone().take()
        let alone = clone.isUnique
        #expect(alone)
        let front: Int? = queue.peek()
        #expect(front == 1)
    }

    @Test
    func `reserve and compact on a shared queue leave the sibling as it was`() {
        var queue = CoWQueue<Int>(minimumCapacity: .init(clamping: 1))
        queue.enqueue(1)
        let sibling = queue
        queue.reserve(minimum: .init(clamping: 8))
        let grown = queue.capacity >= Index<Int>.Count(8)
        #expect(grown)
        queue.compact()
        let exact: Index<Int>.Count = queue.capacity
        let front: Int? = queue.peek()
        let siblingFront: Int? = sibling.peek()
        #expect(exact == Index<Int>.Count(1))
        #expect(front == 1)
        #expect(siblingFront == 1)
    }

    @Test
    func `copies share until mutation; dequeue detaches from the sibling`() {
        var q1 = CoWQueue<Int>(minimumCapacity: .init(clamping: 4))
        q1.enqueue(7)
        q1.enqueue(8)
        let q2 = q1
        let popped: Int? = q1.dequeue()
        #expect(popped == 7)
        let mine: Index<Int>.Count = q1.count
        let theirs: Index<Int>.Count = q2.count
        #expect(mine == Index<Int>.Count(1))
        #expect(theirs == Index<Int>.Count(2))
        let theirFront: Int? = q2.peek()
        #expect(theirFront == 7)
    }

    @Test
    func `enqueue through the box preserves siblings`() {
        var q1 = CoWQueue<Int>(minimumCapacity: .init(clamping: 2))
        q1.enqueue(1)
        let q2 = q1
        q1.enqueue(2)
        let mine: Index<Int>.Count = q1.count
        let theirs: Index<Int>.Count = q2.count
        #expect(mine == Index<Int>.Count(2))
        #expect(theirs == Index<Int>.Count(1))
    }

    @Test
    func `changing an element of a copied queue leaves the sibling as it was`() {
        var queue = CoWQueue<Int>(minimumCapacity: .init(clamping: 2))
        queue.enqueue(1)
        let sibling = queue
        queue.withElement(mutatingAt: 0) { $0 = 100 }
        let mine: Int? = queue.peek()
        let theirs: Int? = sibling.peek()
        #expect(mine == 100)
        #expect(theirs == 1)
    }

    @Test
    func `the CoW bounded column keeps the fixed contract and detaches on write`() {
        var q1 = CoWFixedQueue<Int>(capacity: .init(clamping: 2))
        _ = q1.enqueue(1)
        _ = q1.enqueue(2)
        let q2 = q1
        let refused = q1.enqueue(3)
        #expect(refused == 3)
        q1.removeAll(capacity: .kept)
        let mine = q1.isEmpty
        let theirs: Index<Int>.Count = q2.count
        #expect(mine)
        #expect(theirs == Index<Int>.Count(2))
    }

    @Test
    func `generic clone always detaches the CoW column; carriers chain through Shared`() {
        var q = CoWQueue<Int>(minimumCapacity: .init(clamping: 4))
        q.enqueue(1)
        q.enqueue(2)
        var c = q.clone()
        _ = c.dequeue()
        let mine: Int? = q.peek()
        let theirs: Int? = c.peek()
        #expect(mine == 1)
        #expect(theirs == 2)

        var x = CoWQueue<Int>(minimumCapacity: .init(clamping: 2))
        x.enqueue(1)
        var y = CoWQueue<Int>(minimumCapacity: .init(clamping: 8))
        y.enqueue(1)
        #expect(x == y)
        y.enqueue(2)
        #expect(x != y)
        var h1 = Hasher()
        var h2 = Hasher()
        x.hash(into: &h1)
        var x2 = x
        x2.withElement(mutatingAt: 0) { $0 = 1 }
        x2.hash(into: &h2)
        #expect(h1.finalize() == h2.finalize())
    }
}

extension `Queue Tests` {
    @Suite
    struct `Queue Teardown Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `Queue Tests`.`Queue Teardown Tests`.Integration {

    @Test
    func `move-only elements flow through and tear down exactly once (wrapped state)`() {
        let census = Census()
        do {
            var q = MoveQueue<QueueItem>(minimumCapacity: .init(clamping: 4))
            q.enqueue(QueueItem(1, census))
            q.enqueue(QueueItem(2, census))
            q.enqueue(QueueItem(3, census))
            q.enqueue(QueueItem(4, census))
            if let first = q.dequeue() {
                let id = first.id
                #expect(id == 1)
            } else {
                Issue.record("expected the front element")
            }
            _ = q.dequeue()
            q.enqueue(QueueItem(5, census))
            let mid = census.destroyed.sorted()
            #expect(mid == [1, 2])
            let v = q.withElement(at: 0) { $0.id }
            #expect(v == 3)
        }
        let all = census.destroyed.sorted()
        #expect(all == [1, 2, 3, 4, 5])
    }

    @Test
    func `the boxed move-only lane tears down via the box drain`() {
        let census = Census()
        do {
            var q = __Queue<Buffer<GrowableRing<QueueItem>>.Shared>(
                minimumCapacity: .init(clamping: 2)
            )
            q.enqueue(QueueItem(1, census))
            q.enqueue(QueueItem(2, census))
            let n: Index<QueueItem>.Count = q.count
            #expect(n == Index<QueueItem>.Count(2))
        }
        let all = census.destroyed.sorted()
        #expect(all == [1, 2])
    }

    @Test
    func `a full bounded queue hands the refused move-only element back intact`() {
        let census = Census()
        do {
            var q = FixedQueue<QueueItem>(capacity: .init(clamping: 1))
            if let unexpected = q.enqueue(QueueItem(1, census)) {
                Issue.record("refused \(unexpected.id) with free capacity")
            }
            if let refused = q.enqueue(QueueItem(2, census)) {
                let id = refused.id
                #expect(id == 2)
                let alive = census.destroyed.sorted()
                #expect(alive == [])
            } else {
                Issue.record("expected the full queue to hand the element back")
            }
            let count = q.count
            #expect(count == Index<QueueItem>.Count(1))
        }
        let all = census.destroyed.sorted()
        #expect(all == [1, 2])
    }

    @Test
    func `a full shared bounded queue hands the refused move-only element back intact`() {
        let census = Census()
        do {
            var q = CoWFixedQueue<QueueItem>(capacity: .init(clamping: 1))
            if let unexpected = q.enqueue(QueueItem(1, census)) {
                Issue.record("refused \(unexpected.id) with free capacity")
            }
            if let refused = q.enqueue(QueueItem(2, census)) {
                let id = refused.id
                #expect(id == 2)
                let alive = census.destroyed.sorted()
                #expect(alive == [])
            } else {
                Issue.record("expected the full queue to hand the element back")
            }
        }
        let all = census.destroyed.sorted()
        #expect(all == [1, 2])
    }
}

private final class Census {
    var destroyed: [Int] = []
}

private struct QueueItem: ~Copyable {
    let id: Int
    let census: Census
    init(_ id: Int, _ census: Census) {
        self.id = id
        self.census = census
    }
    deinit { census.destroyed.append(id) }
}

extension `Queue Tests` {
    @Suite
    struct `Queue Iteration Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `Queue Tests`.`Queue Iteration Tests`.Unit {

    @Test
    func `forEach walks front-to-back across the wrap; Sequenceable consumes through the column`() {
        var q = MoveQueue<Int>(minimumCapacity: .init(clamping: 4))
        q.enqueue(1)
        q.enqueue(2)
        q.enqueue(3)
        q.enqueue(4)
        _ = q.dequeue()
        _ = q.dequeue()
        q.enqueue(5)
        var walked: [Int] = []
        q.forEach { walked.append($0) }
        #expect(walked == [3, 4, 5])

        var it = q.makeIterator()
        var seen: [Int] = []
        while let x = it.next() { seen.append(x) }
        #expect(seen == [3, 4, 5])
    }

    @Test
    func `sendable composes through the columns`() {
        let a = MoveQueue<Int>(minimumCapacity: .init(clamping: 1))
        requireSendable(a)
        let b = CoWQueue<Int>(minimumCapacity: .init(clamping: 1))
        requireSendable(b)
        let c = FixedQueue<Int>(capacity: .init(clamping: 1))
        requireSendable(c)
        #expect(Bool(true))
    }
}

private func requireSendable<T: Sendable & ~Copyable>(_ value: borrowing T) {}

private func growable<E: ~Copyable>(of _: E.Type) -> __Queue<Buffer<GrowableRing<E>>.Shared> {
    .init(minimumCapacity: .init(clamping: 2))
}

private func bounded<E: ~Copyable>(of _: E.Type) -> __Queue<Buffer<BoundedRing<E>>.Shared> {
    .init(capacity: .init(clamping: 2))
}

extension `Queue Tests` {
    @Suite
    struct `Queue Shared Box Tests` {
        @Test
        func `a queue made for elements that need not be copyable is copied on a write`() {
            let kept = growable(of: Int.self)
            var written = kept
            written.enqueue(1)
            #expect(kept.isEmpty)
            #expect(written.peek() == 1)
        }

        @Test
        func `a bounded queue made for elements that need not be copyable is copied on a write`() {
            let kept = bounded(of: Int.self)
            var written = kept
            _ = written.enqueue(1)
            #expect(kept.isEmpty)
            #expect(written.peek() == 1)
        }
    }
}

private typealias Slots = HeapStorage<Int>.Capacity

extension `Queue Tests` {
    @Suite
    struct `Queue Capacity Tests` {
        @Test
        func `a growing queue refuses a capacity too large for the address space`() {
            #expect(throws: HeapStorage<Int>.Error.self) {
                _ = MoveQueue<Int>(minimumCapacity: try Slots(Index<Int>.Count(UInt.max))).count
            }
            #expect(throws: HeapStorage<Int>.Error.self) {
                var queue = MoveQueue<Int>()
                queue.reserve(minimum: try Slots(Index<Int>.Count(UInt.max)))
            }
        }

        @Test
        func `a shared queue refuses a capacity too large for the address space`() {
            #expect(throws: HeapStorage<Int>.Error.self) {
                _ = CoWQueue<Int>(minimumCapacity: try Slots(Index<Int>.Count(UInt.max))).count
            }
            #expect(throws: HeapStorage<Int>.Error.self) {
                var queue = CoWQueue<Int>()
                queue.reserve(minimum: try Slots(Index<Int>.Count(UInt.max)))
            }
        }

        @Test
        func `a bounded queue refuses a capacity too large for the address space`() {
            #expect(throws: HeapStorage<Int>.Error.self) {
                _ = FixedQueue<Int>(capacity: try Slots(Index<Int>.Count(UInt.max))).count
            }
            #expect(throws: HeapStorage<Int>.Error.self) {
                _ = CoWFixedQueue<Int>(capacity: try Slots(Index<Int>.Count(UInt.max))).count
            }
        }
    }
}
