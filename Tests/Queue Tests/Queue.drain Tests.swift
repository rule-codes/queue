import Memory
import Queue_Test_Support
import Storage
import Testing

enum `Queue.drain Tests` {}

extension `Queue.drain Tests` {
    @Suite
    struct Test {

        private static func queue(_ elements: [Int]) -> Queue<Int> {
            var queue = Queue<Int>(minimumCapacity: .init(clamping: 4))
            for element in elements {
                queue.enqueue(element)
            }
            return queue
        }

        @Test
        func `draining into an empty queue moves every element in order`() {
            let holds = Queue<Int>.Laws.drain({ Self.queue([1, 2, 3]) }, into: { Self.queue([]) }, by: { $0.drain(into: &$1) })
            #expect(holds)
        }

        @Test
        func `draining into a queue that holds elements appends behind them`() {
            let holds = Queue<Int>.Laws.drain({ Self.queue([4, 5, 6, 7, 8]) }, into: { Self.queue([1, 2, 3]) }, by: { $0.drain(into: &$1) })
            #expect(holds)
        }

        @Test
        func `draining an empty queue leaves the destination unchanged`() {
            let holds = Queue<Int>.Laws.drain({ Self.queue([]) }, into: { Self.queue([1, 2]) }, by: { $0.drain(into: &$1) })
            #expect(holds)
        }
    }
}
