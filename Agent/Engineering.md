## Don’t say “fragile” when what you really mean is “brittle”

In software, “fragile” is good! in an ideal code base, flipping a single minus sign to a plus *should* totally invert the behavior! You don’t want to have to hunt down a million fallbacks and default configurations to change something.

Software engineering is not like mechanical engineering. “Robust” systems in software are bad, they’re hard to maintain, hard to debug and reason about, and prone to decay. You always want to be thinking along a “brittle versus flexible” axis, never a “fragile versus robust” axis.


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
