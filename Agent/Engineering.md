## Don’t say “fragile” when what you really mean is “brittle”

In software, “fragile” is good! in an ideal code base, flipping a single minus sign to a plus *should* totally invert the behavior! You don’t want to have to hunt down a million fallbacks and default configurations to change something.

Software engineering is not like mechanical engineering. “Robust” systems in software are bad, they’re hard to maintain, hard to debug and reason about, and prone to decay. You always want to be thinking along a “brittle versus flexible” axis, never a “fragile versus robust” axis.


## Pretend that it rains

A lot of software engineering revolves around preserving invariants. Indeed, one of the reasons we like static compiled languages like Swift is because it allows us to spend less time thinking about and more time making use of invariants. That said, it’s easy to go overboard adding invariants that will be costly to enforce or provide limited value to callers.

One example that often comes up is empty display strings, such as a display name on a social media profile. While enforcing non-emptiness on a string can sometimes be useful — especially if the string encodes a structured value — some strings like display names can be harmlessly empty, and asserting that they are nonempty for the sake of guaranteeing nonemptiness is not always a good idea.

When you work on a codebase across sessions, it’s easy to feel like you’ve “improved” the code in a single session by adding more checks for invariants. But those guarantees might not be that useful in practice, and the diagnostic and error handling machinery needed to enforce those invariants might just end up being more lines of code for your future self to maintain.


## Every test should earn its keep

Adding code does not automatically create an obligation to add a test. A useful test pins a contract that could plausibly regress: a subtle numeric edge case, a non-obvious wire or serialization format (such as mutually exclusive keys or positional layouts), or a concurrency or ordering invariant that higher-level tests cannot isolate.

Tests that only mirror compiler-generated boilerplate, round-trip a trivial struct, check the same shared helper twice through two thin wrappers, or construct a large fake fixture and test-only API surface just to reach a two-line guard mostly add maintenance cost without catching real bugs. When deciding whether a test belongs, ask what concrete regression it would catch that the existing suite would miss. If the answer is “none,” or if keeping it means maintaining a synthetic world that integration, save/reload, or browser tests already exercise, leave it out. Conversely, a small ugly edge-case test is worth keeping even if it looks narrow: those are often the bugs that survive.


## Work around the compiler without reshaping the API

When a compiler or library defect forces a workaround, keep the API callers see the shape it would have without the defect, and put the workaround behind it, with a `TODO` naming the defect. When the defect is fixed, removing the workaround then touches only the type’s own implementation, and none of its callers.

```swift
// good — callers still write `prices[.copper]`; only the storage works around the defect
struct Prices {
    // TODO: switch-per-case `_read` and `_modify` accessors never inline (Swift 6.4), so this
    // stores an `InlineArray` indexed by raw value instead of one field per metal
    private var values: InlineArray<4, Double>
}
extension Prices {
    subscript(metal: Metal) -> Double {
        get { self.values[metal.rawValue] }
        set { self.values[metal.rawValue] = newValue }
    }
}

// bad — the workaround leaks into every caller, which now index by raw value
struct Prices {
    var values: InlineArray<4, Double>
}
let copper: Double = prices.values[Metal.copper.rawValue]
```
