import Bit_Vector
import Index
import Memory_Small
import Queue
import Queue_Small
import Storage
import Testing

enum `Queue.Small Tests` {}

extension `Queue.Small Tests` {
    @Suite
    struct `Queue Small Door Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `Queue.Small Tests`.`Queue Small Door Tests`.Integration {

    @Test
    func `the door resolves and is FIFO across the inline→heap spill (byte budget)`() {

        var q = Queue<Int>.Small<64>(minimumCapacity: .init(clamping: 4))
        let empty = q.isEmpty
        #expect(empty)

        for element in 1...16 { q.enqueue(element) }
        #expect(q.count == Index<Int>.Count(16))

        var seen: [Int] = []
        q.drain { seen.append($0) }
        #expect(seen == Array(1...16))
        let emptyAfter = q.isEmpty
        #expect(emptyAfter)
    }

    @Test
    func
        `the door supports the full growable family surface (enqueue / dequeue / reserve / compact / clear / clone)`()
    {
        var q = Queue<Int>.Small<64>()
        q.enqueue(10)
        q.enqueue(20)
        q.enqueue(30)

        let front = q.dequeue()
        #expect(front == 10)

        q.reserve(minimum: .init(clamping: 32))
        #expect(q.capacity >= Index<Int>.Count(32))
        q.compact()
        #expect(q.count == Index<Int>.Count(2))

        var copy = q.clone()
        copy.enqueue(40)
        #expect(q.count == Index<Int>.Count(2))
        #expect(copy.count == Index<Int>.Count(3))

        q.removeAll(capacity: .kept)
        let cleared = q.isEmpty
        #expect(cleared)
    }

    @Test
    func
        `the door is reachable from a MOVE-ONLY element and tears down exactly once (M1 restatement)`()
    {

        let census = Census()
        do {
            var q = Queue<SmallItem>.Small<64>(minimumCapacity: .init(clamping: 2))
            q.enqueue(SmallItem(1, census))
            q.enqueue(SmallItem(2, census))
            q.enqueue(SmallItem(3, census))
            #expect(q.count == Index<SmallItem>.Count(3))

            if let first = q.dequeue() {
                #expect(first.id == 1)
            } else {
                Issue.record("expected the front element")
            }
        }

        #expect(census.destroyed.sorted() == [1, 2, 3])
    }
}

private final class Census {
    var destroyed: [Int] = []
}

private struct SmallItem: ~Copyable {
    let id: Int
    let census: Census
    init(_ id: Int, _ census: Census) {
        self.id = id
        self.census = census
    }
    deinit { census.destroyed.append(id) }
}
