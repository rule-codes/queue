public import Buffer_Test_Support
public import Queue

extension __Queue where S: ~Copyable {

    @frozen
    public enum Laws {}
}

extension __Queue.Laws where S: ~Copyable, S: Store.`Protocol` & Buffer.`Protocol`, S.Element: Copyable & Equatable {

    @inlinable
    public static func drain(
        _ source: () -> __Queue<S>,
        into destination: () -> __Queue<S>,
        by drain: (inout __Queue<S>, inout __Queue<S>) -> Void
    ) -> Bool {
        var from = source()
        var to = destination()
        var expected: [S.Element] = []
        to.forEach { expected.append($0) }
        from.forEach { expected.append($0) }
        drain(&from, &to)
        var arrived: [S.Element] = []
        to.forEach { arrived.append($0) }
        return from.isEmpty && arrived == expected
    }
}
