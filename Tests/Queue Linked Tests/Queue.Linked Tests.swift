#if BufferLinked
    import Buffer_Ring
    import Index
    import Random
    import Testing

    @testable import Queue_Linked

    enum `Queue.Linked Tests` {}

    extension `Queue.Linked Tests` {
        @Suite
        struct `Queue.Linked — differential vs array oracle` {

            @Test
            func `600 mixed ops match a plain-array oracle (move-only column)`() {
                var rng = Random.Splitmix64(seed: 0x5EED_1157_ADC0_FFEE)
                var queue = Queue<Int>.Linked()
                var oracle: [Int] = []

                for step in 0..<600 {
                    let op = rng.next() % 5
                    let value = Int(rng.next() % 10)
                    switch op {
                    case 0, 1, 2:
                        queue.enqueue(value)
                        oracle.append(value)

                    case 3:
                        let got = queue.dequeue()
                        let want = oracle.isEmpty ? nil : oracle.removeFirst()
                        #expect(got == want, "step \(step): dequeue diverged")

                    default:
                        let front = queue.peek()
                        #expect(front == oracle.first, "step \(step): peek diverged")
                    }

                    let count = queue.count
                    #expect(count == Index<Int>.Count(UInt(oracle.count)), "step \(step): count diverged")
                    let empty = queue.isEmpty
                    #expect(empty == oracle.isEmpty, "step \(step): isEmpty diverged")
                }

                var snapshot: [Int] = []
                queue.forEach { (element: borrowing Int) in snapshot.append(copy element) }
                #expect(snapshot == oracle)

                let iterated = Array(AnyIterator(queue.iterator()))
                #expect(iterated == oracle)
            }

            @Test
            func `reserve makes room, peek lends the front, and removeAll empties`() throws {
                var queue = Queue<Int>.Linked()
                try queue.reserve(minimum: Index<Int>.Count(32))
                let roomy = queue.capacity >= Index<Int>.Count(32)
                #expect(roomy)

                let values = [2, 3]
                var built = Queue<Int>.Linked { values }
                let doubled = built.peek { $0 * 2 }
                #expect(doubled == 4)

                built.removeAll()
                let empty = built.isEmpty
                #expect(empty)
            }

            @Test
            func `a queue made to reserve no room still takes elements in order`() throws {
                var queue = try Queue<Int>.Linked(reservingCapacity: .zero)
                let empty = queue.isEmpty
                #expect(empty)
                for value in 1...9 { queue.enqueue(value) }
                var taken: [Int] = []
                while let value = queue.dequeue() { taken.append(value) }
                #expect(taken == Array(1...9))
            }

            @Test
            func `a capacity past the address space throws and the queue keeps its elements`() throws {
                let most = Index<Int>.Count(UInt(Int.max))
                #expect(throws: (any Swift.Error).self) { _ = try Queue<Int>.Linked(reservingCapacity: most).count }
                var queue = Queue<Int>.Linked()
                #expect(queue.enqueue(1) == nil)
                #expect(throws: (any Swift.Error).self) { try queue.reserve(minimum: most) }
                #expect(queue.dequeue() == 1)
            }

            @Test
            func `drain takes from the front while the predicate holds`() {
                var queue = Queue<Int>.Linked { [1, 2, 3, 1] }
                var taken: [Int] = []
                queue.drain(while: { $0 < 3 }, into: { taken.append($0) })

                #expect(taken == [1, 2])
                let left = queue.count
                #expect(left == Index<Int>.Count(2))
                let front = queue.peek()
                #expect(front == 3)
            }

            @Test
            func `move-only elements drain in FIFO order`() {
                struct Token: ~Copyable { let value: Int }
                var queue = Queue<Token>.Linked()
                for value in 0..<200 { queue.enqueue(Token(value: value)) }

                var drained: [Int] = []
                while let token = queue.dequeue() {
                    drained.append(token.value)
                }
                #expect(drained == Array(0..<200))
                let empty = queue.isEmpty
                #expect(empty)
            }
        }
    }
#endif
