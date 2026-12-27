# queue

Use this package when elements, including ~Copyable ones, must leave in the order they arrived: enqueue at the back, dequeue from the front, nothing else.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/queue", branch: "main")`
- `.product(name: "Queue", package: "queue")`
- `.product(name: "Queue Small", package: "queue")`
- `.product(name: "Queue Linked", package: "queue")`
- `.product(name: "Queue Test Support", package: "queue")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Queue` (library)
- `Queue Small` (library)
- `Queue Linked` (library)
- `Queue Test Support` (library)

## Traits

- `BufferLinked`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Queue

- `Queue` (typealias)
- `__Queue` (struct)
- `__Queue.Bounded` (typealias)

### Queue_Linked

- `__Queue.Linked` (typealias)
- `__QueueLinked` (struct)
- `__QueueLinked.Builder` (enum)
- `__QueueLinked.Error` (typealias)
- `__QueueLinkedError` (enum)

### Queue_Small

- `__Queue.Small` (typealias)

### Queue_Test_Support

- `__Queue.Laws` (enum)

## Laws

- `__Queue.Laws.drain(_:into:by:)`
