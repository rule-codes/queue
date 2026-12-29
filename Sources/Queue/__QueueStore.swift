public import Buffer
public import Buffer_Ring
public import Buffer_Sharing
public import Store

public protocol __QueueStore: Store.`Protocol`, Buffer.`Protocol`, ~Copyable {}

extension Buffer.Ring: __QueueStore where S: ~Copyable {}

extension Buffer.Ring.Bounded: __QueueStore where S: ~Copyable {}

extension __BufferShared: __QueueStore where B: __QueueStore & ~Copyable, Value: ~Copyable {}
