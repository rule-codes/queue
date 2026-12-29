#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Ring
    import Buffer_Sharing
    import Index
    import Memory
    import Queue
    import Storage
    import Testing

    private typealias Ring = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Ring
    private typealias Unique = __Queue<Ring>
    private typealias Bounded = __Queue<Ring.Bounded>
    private typealias Shared = __Queue<Buffer<Ring>.Shared>
    private typealias SharedBounded = __Queue<Buffer<Ring.Bounded>.Shared>

    extension Allocations {
        private static func filled() -> Unique {
            var made = Unique(minimumCapacity: .init(clamping: 4))
            made.enqueue(1)
            made.enqueue(2)
            return made
        }

        private static func shared() -> Shared {
            var made = Shared(minimumCapacity: .init(clamping: 4))
            made.enqueue(1)
            made.enqueue(2)
            return made
        }

        @Test
        func `Queue init minimum capacity by hand`() {
            Self.record(
                "__Queue.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 1
            ) {
                let made = Unique(minimumCapacity: .init(clamping: 4))
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Queue init shared minimum capacity by hand`() {
            Self.record(
                "__Queue.init(minimumCapacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 2
            ) {
                let made = Shared(minimumCapacity: .init(clamping: 4))
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Queue init capacity by hand`() {
            Self.record(
                "__Queue.init(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 1
            ) {
                let made = Bounded(capacity: .init(clamping: 4))
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Queue init shared capacity by hand`() {
            Self.record(
                "__Queue.init(capacity: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 2
            ) {
                let made = SharedBounded(capacity: .init(clamping: 4))
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Queue enqueue by hand`() {
            var scratch = Unique(minimumCapacity: .init(clamping: 4))
            Self.record(
                "__Queue.enqueue(_: E) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                scratch.enqueue(3)
                Benchmark.consume(scratch.dequeue())
            }
        }

        @Test
        func `Queue enqueue shared by hand`() {
            var sharedScratch = Shared(minimumCapacity: .init(clamping: 4))
            Self.record(
                "__Queue.enqueue(_: E) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                sharedScratch.enqueue(3)
                Benchmark.consume(sharedScratch.dequeue())
            }
        }

        @Test
        func `Queue enqueue bounded by hand`() {
            var bounded = Bounded(capacity: .init(clamping: 4))
            Self.record(
                "__Queue.enqueue(_: E) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 0
            ) {
                Benchmark.consume(bounded.enqueue(3))
                Benchmark.consume(bounded.dequeue())
            }
        }

        @Test
        func `Queue enqueue shared bounded by hand`() {
            var sharedBounded = SharedBounded(capacity: .init(clamping: 4))
            Self.record(
                "__Queue.enqueue(_: E) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 0
            ) {
                Benchmark.consume(sharedBounded.enqueue(3))
                Benchmark.consume(sharedBounded.dequeue())
            }
        }

        @Test
        func `Queue clear by hand`() {
            var scratch = Unique(minimumCapacity: .init(clamping: 4))
            Self.record(
                "__Queue.removeAll(capacity: Buffer<S>.Retention) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                scratch.enqueue(7)
                scratch.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Queue clear bounded by hand`() {
            var bounded = Bounded(capacity: .init(clamping: 4))
            Self.record(
                "__Queue.removeAll(capacity: Buffer<S>.Retention) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 0
            ) {
                Benchmark.consume(bounded.enqueue(7))
                bounded.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Queue clear shared by hand`() {
            var sharedScratch = Shared(minimumCapacity: .init(clamping: 4))
            Self.record(
                "__Queue.removeAll(capacity: Buffer<S>.Retention) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                sharedScratch.enqueue(7)
                sharedScratch.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Queue clear shared bounded by hand`() {
            var sharedBounded = SharedBounded(capacity: .init(clamping: 4))
            Self.record(
                "__Queue.removeAll(capacity: Buffer<S>.Retention) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 0
            ) {
                Benchmark.consume(sharedBounded.enqueue(7))
                sharedBounded.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Queue reserve by hand`() {
            var scratch = Unique(minimumCapacity: .init(clamping: 4))
            Self.record(
                "__Queue.reserve(minimum: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                scratch.reserve(minimum: .init(clamping: 2))
            }
        }

        @Test
        func `Queue reserve shared by hand`() {
            var sharedScratch = Shared(minimumCapacity: .init(clamping: 4))
            Self.record(
                "__Queue.reserve(minimum: Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>.Capacity) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                sharedScratch.reserve(minimum: .init(clamping: 2))
            }
        }

        @Test
        func `Queue compact by hand`() {
            var scratch = Unique(minimumCapacity: .init(clamping: 4))
            Self.record(
                "__Queue.compact() where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                scratch.enqueue(8)
                scratch.compact()
                Benchmark.consume(scratch.dequeue())
            }
        }

        @Test
        func `Queue compact shared by hand`() {
            var sharedScratch = Shared(minimumCapacity: .init(clamping: 4))
            Self.record(
                "__Queue.compact() where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                sharedScratch.enqueue(8)
                sharedScratch.compact()
                Benchmark.consume(sharedScratch.dequeue())
            }
        }

        @Test
        func `Queue clone by hand`() {
            let filled = Self.filled()
            Self.record(
                "__Queue.clone() where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 1
            ) {
                let made = filled.clone()
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Queue clone bounded by hand`() {
            let bounded = Bounded(capacity: .init(clamping: 4))
            Self.record(
                "__Queue.clone() where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 1
            ) {
                let made = bounded.clone()
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Queue clone shared by hand`() {
            let shared = Self.shared()
            Self.record(
                "__Queue.clone() where S: Copyable, S: Store.`Protocol`",
                expected: 2
            ) {
                let made = shared.clone()
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Queue capacity by hand`() {
            let filled = Self.filled()
            Self.record("__Queue.capacity", expected: 0) { Benchmark.consume(filled.capacity) }
        }

        @Test
        func `Queue count by hand`() {
            let filled = Self.filled()
            Self.record("__Queue.count", expected: 0) { Benchmark.consume(filled.count) }
        }

        @Test
        func `Queue free capacity by hand`() {
            let filled = Self.filled()
            Self.record("__Queue.freeCapacity", expected: 0) { Benchmark.consume(filled.freeCapacity) }
        }

        @Test
        func `Queue isEmpty by hand`() {
            let filled = Self.filled()
            Self.record("__Queue.isEmpty", expected: 0) { Benchmark.consume(filled.isEmpty) }
        }

        @Test
        func `Queue peek by hand`() {
            let filled = Self.filled()
            Self.record("__Queue.peek()", expected: 0) { Benchmark.consume(filled.peek()) }
        }

        @Test
        func `Queue peek body by hand`() {
            let filled = Self.filled()
            Self.record("__Queue.peek(_:)", expected: 0) { Benchmark.consume(filled.peek { $0 }) }
        }

        @Test
        func `Queue element at by hand`() {
            let filled = Self.filled()
            Self.record("__Queue.element(at:)", expected: 0) { Benchmark.consume(filled.element(at: 1)) }
        }

        @Test
        func `Queue with element by hand`() {
            let filled = Self.filled()
            Self.record("__Queue.withElement(at:_:)", expected: 0) {
                Benchmark.consume(filled.withElement(at: 1) { $0 })
            }
        }

        @Test
        func `Queue with element mutating by hand`() {
            var filled = Self.filled()
            Self.record("__Queue.withElement(mutatingAt:_:)", expected: 0) {
                Benchmark.consume(
                    filled.withElement(mutatingAt: 1) { element in
                        element += 1
                        return element
                    }
                )
            }
        }

        @Test
        func `Queue for each by hand`() {
            let filled = Self.filled()
            Self.record("__Queue.forEach(_:)", expected: 0) { filled.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Queue dequeue by hand`() {
            var scratch = Unique(minimumCapacity: .init(clamping: 4))
            Self.record("__Queue.dequeue()", expected: 0) {
                scratch.enqueue(4)
                Benchmark.consume(scratch.dequeue())
            }
        }

        @Test
        func `Queue drain by hand`() {
            var scratch = Unique(minimumCapacity: .init(clamping: 4))
            Self.record("__Queue.drain(_:)", expected: 0) {
                scratch.enqueue(5)
                scratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Queue drain into by hand`() {
            var scratch = Unique(minimumCapacity: .init(clamping: 4))
            var other = Unique(minimumCapacity: .init(clamping: 4))
            Self.record("__Queue.drain(into:)", expected: 0) {
                scratch.enqueue(6)
                scratch.drain(into: &other)
                other.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Queue make iterator by hand`() {
            Self.record("__Queue.makeIterator()", expected: 1) {
                var made = Unique(minimumCapacity: .init(clamping: 2))
                made.enqueue(1)
                var iterator = made.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Queue equal by hand`() {
            let shared = Self.shared()
            Self.record("__Queue.==(_:_:)", expected: 0) { Benchmark.consume(shared == shared) }
        }

        @Test
        func `Queue hash by hand`() {
            let shared = Self.shared()
            Self.record("__Queue.hash(into:)", expected: 0) {
                var hasher = Hasher()
                shared.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `Queue take by hand`() {
            let shared = Self.shared()
            Self.record("__Queue.take()", expected: 0) {
                let copy = shared
                Benchmark.consume(copy.take().count)
            }
        }
    }
#endif
