public import Queue_Primitive
public import Sequence

extension __Queue: Sequenceable where S: Sequenceable & ~Copyable, S.Iterator: Escapable {

    @inlinable
    public consuming func makeIterator() -> S.Iterator {
        take().makeIterator()
    }
}
