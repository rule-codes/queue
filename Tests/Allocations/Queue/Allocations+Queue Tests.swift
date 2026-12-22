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
        // SAFETY: the counted suite is serialized; each test body leaves this fixture as it found it.
        nonisolated(unsafe) private static var filled: Unique = {
            var made = Unique(minimumCapacity: 4)
            made.enqueue(1)
            made.enqueue(2)
            return made
        }()
        // SAFETY: the counted suite is serialized; each test body leaves this fixture as it found it.
        nonisolated(unsafe) private static var scratch = Unique(minimumCapacity: 4)
        // SAFETY: the counted suite is serialized; each test body leaves this fixture as it found it.
        nonisolated(unsafe) private static var other = Unique(minimumCapacity: 4)
        // SAFETY: the counted suite is serialized; each test body leaves this fixture as it found it.
        nonisolated(unsafe) private static var bounded = Bounded(capacity: 4)
        // SAFETY: the counted suite is serialized; each test body leaves this fixture as it found it.
        nonisolated(unsafe) private static var shared: Shared = {
            var made = Shared(minimumCapacity: 4)
            made.enqueue(1)
            made.enqueue(2)
            return made
        }()
        // SAFETY: the counted suite is serialized; each test body leaves this fixture as it found it.
        nonisolated(unsafe) private static var sharedBounded = SharedBounded(capacity: 4)
        // SAFETY: the counted suite is serialized; each test body leaves this fixture as it found it.
        nonisolated(unsafe) private static var sharedScratch = Shared(minimumCapacity: 4)

        @Test
        func `Queue init minimum capacity by hand`() {
            Self.record(
                "__Queue.init(minimumCapacity: Index::Index<E>.Count) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 1
            ) {
                let made = Unique(minimumCapacity: 4)
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Queue init shared minimum capacity by hand`() {
            Self.record(
                "__Queue.init(minimumCapacity: Index::Index<E>.Count) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 2
            ) {
                let made = Shared(minimumCapacity: 4)
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Queue init capacity by hand`() {
            Self.record(
                "__Queue.init(capacity: Index::Index<E>.Count) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 1
            ) {
                let made = Bounded(capacity: 4)
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Queue init shared capacity by hand`() {
            Self.record(
                "__Queue.init(capacity: Index::Index<E>.Count) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 2
            ) {
                let made = SharedBounded(capacity: 4)
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Queue enqueue by hand`() {
            Self.record(
                "__Queue.enqueue(_: E) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                Self.scratch.enqueue(3)
                Benchmark.consume(Self.scratch.dequeue())
            }
        }

        @Test
        func `Queue enqueue shared by hand`() {
            Self.record(
                "__Queue.enqueue(_: E) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                Self.sharedScratch.enqueue(3)
                Benchmark.consume(Self.sharedScratch.dequeue())
            }
        }

        @Test
        func `Queue enqueue bounded by hand`() {
            Self.record(
                "__Queue.enqueue(_: E) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 0
            ) {
                Benchmark.consume(Self.bounded.enqueue(3))
                Benchmark.consume(Self.bounded.dequeue())
            }
        }

        @Test
        func `Queue enqueue shared bounded by hand`() {
            Self.record(
                "__Queue.enqueue(_: E) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 0
            ) {
                Benchmark.consume(Self.sharedBounded.enqueue(3))
                Benchmark.consume(Self.sharedBounded.dequeue())
            }
        }

        @Test
        func `Queue clear by hand`() {
            Self.record(
                "__Queue.removeAll(capacity: Buffer<S>.Retention) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                Self.scratch.enqueue(7)
                Self.scratch.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Queue clear bounded by hand`() {
            Self.record(
                "__Queue.removeAll(capacity: Buffer<S>.Retention) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 0
            ) {
                Benchmark.consume(Self.bounded.enqueue(7))
                Self.bounded.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Queue clear shared by hand`() {
            Self.record(
                "__Queue.removeAll(capacity: Buffer<S>.Retention) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                Self.sharedScratch.enqueue(7)
                Self.sharedScratch.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Queue clear shared bounded by hand`() {
            Self.record(
                "__Queue.removeAll(capacity: Buffer<S>.Retention) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded>.Shared",
                expected: 0
            ) {
                Benchmark.consume(Self.sharedBounded.enqueue(7))
                Self.sharedBounded.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Queue reserve by hand`() {
            Self.record(
                "__Queue.reserve(minimum: Index::Index<E>.Count) where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                Self.scratch.reserve(minimum: 2)
            }
        }

        @Test
        func `Queue reserve shared by hand`() {
            Self.record(
                "__Queue.reserve(minimum: Index::Index<E>.Count) where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                Self.sharedScratch.reserve(minimum: 2)
            }
        }

        @Test
        func `Queue compact by hand`() {
            Self.record(
                "__Queue.compact() where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 0
            ) {
                Self.scratch.enqueue(8)
                Self.scratch.compact()
                Benchmark.consume(Self.scratch.dequeue())
            }
        }

        @Test
        func `Queue compact shared by hand`() {
            Self.record(
                "__Queue.compact() where S == Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>.Shared",
                expected: 0
            ) {
                Self.sharedScratch.enqueue(8)
                Self.sharedScratch.compact()
                Benchmark.consume(Self.sharedScratch.dequeue())
            }
        }

        @Test
        func `Queue clone by hand`() {
            Self.record(
                "__Queue.clone() where Resource: Memory.Growable, S == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring",
                expected: 1
            ) {
                let made = Self.filled.clone()
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Queue clone bounded by hand`() {
            Self.record(
                "__Queue.clone() where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring.Bounded",
                expected: 1
            ) {
                let made = Self.bounded.clone()
                Benchmark.consume(made.capacity)
            }
        }

        @Test
        func `Queue clone shared by hand`() {
            Self.record(
                "__Queue.clone() where S: Copyable, S: Store.`Protocol`",
                expected: 2
            ) {
                let made = Self.shared.clone()
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Queue capacity by hand`() {
            Self.record("__Queue.capacity", expected: 0) { Benchmark.consume(Self.filled.capacity) }
        }

        @Test
        func `Queue count by hand`() {
            Self.record("__Queue.count", expected: 0) { Benchmark.consume(Self.filled.count) }
        }

        @Test
        func `Queue free capacity by hand`() {
            Self.record("__Queue.freeCapacity", expected: 0) { Benchmark.consume(Self.filled.freeCapacity) }
        }

        @Test
        func `Queue isEmpty by hand`() {
            Self.record("__Queue.isEmpty", expected: 0) { Benchmark.consume(Self.filled.isEmpty) }
        }

        @Test
        func `Queue peek by hand`() {
            Self.record("__Queue.peek()", expected: 0) { Benchmark.consume(Self.filled.peek()) }
        }

        @Test
        func `Queue peek body by hand`() {
            Self.record("__Queue.peek(_:)", expected: 0) { Benchmark.consume(Self.filled.peek { $0 }) }
        }

        @Test
        func `Queue subscript by hand`() {
            Self.record("__Queue.subscript(_:)", expected: 0) { Benchmark.consume(Self.filled[1]) }
        }

        @Test
        func `Queue element at by hand`() {
            Self.record("__Queue.element(at:)", expected: 0) { Benchmark.consume(Self.filled.element(at: 1)) }
        }

        @Test
        func `Queue with element by hand`() {
            Self.record("__Queue.withElement(at:_:)", expected: 0) {
                Benchmark.consume(Self.filled.withElement(at: 1) { $0 })
            }
        }

        @Test
        func `Queue for each by hand`() {
            Self.record("__Queue.forEach(_:)", expected: 0) { Self.filled.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Queue dequeue by hand`() {
            Self.record("__Queue.dequeue()", expected: 0) {
                Self.scratch.enqueue(4)
                Benchmark.consume(Self.scratch.dequeue())
            }
        }

        @Test
        func `Queue drain by hand`() {
            Self.record("__Queue.drain(_:)", expected: 0) {
                Self.scratch.enqueue(5)
                Self.scratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Queue drain into by hand`() {
            Self.record("__Queue.drain(into:)", expected: 0) {
                Self.scratch.enqueue(6)
                Self.scratch.drain(into: &Self.other)
                Self.other.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Queue make iterator by hand`() {
            Self.record("__Queue.makeIterator()", expected: 1) {
                var made = Unique(minimumCapacity: 2)
                made.enqueue(1)
                var iterator = made.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Queue equal by hand`() {
            Self.record("__Queue.==(_:_:)", expected: 0) { Benchmark.consume(Self.shared == Self.shared) }
        }

        @Test
        func `Queue hash by hand`() {
            Self.record("__Queue.hash(into:)", expected: 0) {
                var hasher = Hasher()
                Self.shared.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `Queue take by hand`() {
            Self.record("__Queue.take()", expected: 0) {
                let copy = Self.shared
                Benchmark.consume(copy.take().count)
            }
        }
    }
#endif
