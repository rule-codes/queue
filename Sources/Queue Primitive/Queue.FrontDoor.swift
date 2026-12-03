public import Buffer
public import Buffer_Ring
public import Memory
public import Memory_Allocator
public import Storage

public typealias Queue<E: ~Copyable> =
    __Queue<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Ring>
