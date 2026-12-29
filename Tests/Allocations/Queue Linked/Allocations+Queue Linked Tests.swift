#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Queue
    import Queue_Linked
    import Testing

    private typealias Linked = Queue<Int>.Linked

    extension Allocations {
        private static func filled() throws -> Linked {
            var made = try Linked(reservingCapacity: 4)
            made.enqueue(1)
            made.enqueue(2)
            return made
        }

        @Test
        func `Linked init by hand`() {
            Self.record("__QueueLinked.init()", expected: 3) {
                let made = Linked()
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Linked init reserving by hand`() throws {
            Self.record("__QueueLinked.init(reservingCapacity:)", expected: 3) {
                do {
                    let made = try Linked(reservingCapacity: 4)
                    Benchmark.consume(made.capacity)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `Linked init builder by hand`() {
            Self.record("__QueueLinked.init(_:)", expected: 3) {
                let made = Linked { 1 }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Linked capacity by hand`() throws {
            let filled = try Self.filled()
            Self.record("__QueueLinked.capacity", expected: 0) { Benchmark.consume(filled.capacity) }
        }

        @Test
        func `Linked count by hand`() throws {
            let filled = try Self.filled()
            Self.record("__QueueLinked.count", expected: 0) { Benchmark.consume(filled.count) }
        }

        @Test
        func `Linked isEmpty by hand`() throws {
            let filled = try Self.filled()
            Self.record("__QueueLinked.isEmpty", expected: 0) { Benchmark.consume(filled.isEmpty) }
        }

        @Test
        func `Linked peek by hand`() throws {
            let filled = try Self.filled()
            Self.record("__QueueLinked.peek()", expected: 0) { Benchmark.consume(filled.peek()) }
        }

        @Test
        func `Linked peek body by hand`() throws {
            let filled = try Self.filled()
            Self.record("__QueueLinked.peek(_:)", expected: 0) { Benchmark.consume(filled.peek { $0 }) }
        }

        @Test
        func `Linked for each by hand`() throws {
            let filled = try Self.filled()
            Self.record("__QueueLinked.forEach(_:)", expected: 0) { filled.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Linked make iterator by hand`() throws {
            let filled = try Self.filled()
            Self.record("__QueueLinked.iterator()", expected: 2) {
                var iterator = filled.iterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Linked enqueue by hand`() throws {
            var scratch = try Linked(reservingCapacity: 4)
            Self.record("__QueueLinked.enqueue(_:)", expected: 0) {
                scratch.enqueue(3)
                Benchmark.consume(scratch.dequeue())
            }
        }

        @Test
        func `Linked dequeue by hand`() throws {
            var scratch = try Linked(reservingCapacity: 4)
            Self.record("__QueueLinked.dequeue()", expected: 0) {
                scratch.enqueue(4)
                Benchmark.consume(scratch.dequeue())
            }
        }

        @Test
        func `Linked drain while by hand`() throws {
            var scratch = try Linked(reservingCapacity: 4)
            Self.record("__QueueLinked.drain(while:into:)", expected: 0) {
                scratch.enqueue(5)
                scratch.drain(while: { _ in true }, into: { Benchmark.consume($0) })
            }
        }

        @Test
        func `Linked remove all by hand`() throws {
            var scratch = try Linked(reservingCapacity: 4)
            Self.record("__QueueLinked.removeAll()", expected: 0) {
                scratch.enqueue(6)
                scratch.removeAll()
            }
        }

        @Test
        func `Linked reserve by hand`() throws {
            var scratch = try Linked(reservingCapacity: 4)
            Self.record("__QueueLinked.reserve(minimum:)", expected: 0) {
                do {
                    try scratch.reserve(minimum: 2)
                } catch {
                    Benchmark.consume(0)
                }
            }
        }

        @Test
        func `Linked build block by hand`() {
            Self.record("__QueueLinked.Builder.buildBlock()", expected: 3) {
                Benchmark.consume(Linked.Builder.buildBlock().count)
            }
        }

        @Test
        func `Linked build expression by hand`() {
            Self.record("__QueueLinked.Builder.buildExpression(_: Queue<Element>.Linked)", expected: 3) {
                Benchmark.consume(Linked.Builder.buildExpression(Linked()).count)
            }
        }

        @Test
        func `Linked build partial block first by hand`() {
            Self.record("__QueueLinked.Builder.buildPartialBlock(first: Queue<Element>.Linked)", expected: 3) {
                Benchmark.consume(Linked.Builder.buildPartialBlock(first: Linked()).count)
            }
        }

        @Test
        func `Linked build partial block accumulated by hand`() {
            Self.record("__QueueLinked.Builder.buildPartialBlock(accumulated:next:)", expected: 6) {
                Benchmark.consume(Linked.Builder.buildPartialBlock(accumulated: Linked(), next: Linked()).count)
            }
        }

        @Test
        func `Linked build optional by hand`() {
            Self.record("__QueueLinked.Builder.buildOptional(_:)", expected: 3) {
                Benchmark.consume(Linked.Builder.buildOptional(nil).count)
            }
        }

        @Test
        func `Linked build either first by hand`() {
            Self.record("__QueueLinked.Builder.buildEither(first:)", expected: 3) {
                Benchmark.consume(Linked.Builder.buildEither(first: Linked()).count)
            }
        }

        @Test
        func `Linked build either second by hand`() {
            Self.record("__QueueLinked.Builder.buildEither(second:)", expected: 3) {
                Benchmark.consume(Linked.Builder.buildEither(second: Linked()).count)
            }
        }

        @Test
        func `Linked build limited availability by hand`() {
            Self.record("__QueueLinked.Builder.buildLimitedAvailability(_:)", expected: 3) {
                Benchmark.consume(Linked.Builder.buildLimitedAvailability(Linked()).count)
            }
        }

        @Test
        func `Linked build expression element by hand`() {
            Self.record("__QueueLinked.Builder.buildExpression(_: Element)", expected: 3) {
                Benchmark.consume(Linked.Builder.buildExpression(1 as Int).count)
            }
        }

        @Test
        func `Linked build expression optional by hand`() {
            Self.record("__QueueLinked.Builder.buildExpression(_: Element?)", expected: 3) {
                Benchmark.consume(Linked.Builder.buildExpression(nil as Int?).count)
            }
        }

        @Test
        func `Linked build expression sequence by hand`() {
            Self.record("__QueueLinked.Builder.buildExpression(_: Seq)", expected: 3) {
                Benchmark.consume(Linked.Builder.buildExpression([Int]()).count)
            }
        }

        @Test
        func `Linked build partial block first void by hand`() {
            Self.record("__QueueLinked.Builder.buildPartialBlock(first: Void)", expected: 3) {
                Benchmark.consume(Linked.Builder.buildPartialBlock(first: ()).count)
            }
        }
    }
#endif
