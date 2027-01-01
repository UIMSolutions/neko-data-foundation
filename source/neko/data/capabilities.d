// SPDX-License-Identifier: Apache-2.0
/// Logical model support for a single endpoint. No permissions or availability implied.
module neko.data.capabilities;

import std.traits : EnumMembers;


/// Stable identifiers for configuration and interoperability. Never serialize ordinals.
enum DataModel : string
{
    relational = "relational",
    keyValue = "key-value",
    document = "document",
    graph = "graph",
    timeSeries = "time-series",
    spatial = "spatial",
    vector = "vector",
    analytical = "analytical",
    fullText = "full-text",
    eventStore = "event-store",
    objectStorage = "object-storage"
}

/// Value semantics. No wildcard, implied model support or driver names.
struct DataCapabilities
{
    @safe pure nothrow @nogc:
    private uint mask;
    static assert(EnumMembers!DataModel.length <= uint.sizeof * 8);

    private static uint bit(string id)
    {
        foreach (index, model; EnumMembers!DataModel)
            if (id == model) return 1u << index;
        return 0;
    }

    /// Reject unknown or duplicate identifiers without changing the set.
    bool add(string id)
    {
        auto flag = bit(id);
        if (!flag || (mask & flag)) return false;
        mask |= flag;
        return true;
    }

    bool supports(string id) const
    {
        return (mask & bit(id)) != 0;
    }

    /// Validate the complete requested profile, including identifiers from configuration.
    bool satisfies(scope const(string)[] required) const
    {
        if (!required.length) return false;
        DataCapabilities seen;
        foreach (id; required)
            if (!seen.add(id) || !supports(id)) return false;
        return true;
    }
}

@safe unittest
{
    DataCapabilities profile;
    assert(!profile.supports(DataModel.graph));
    assert(profile.add(DataModel.graph));
    assert(!profile.add("graph"));
    assert(!profile.add("Graph"));
    assert(!profile.add(""));
    assert(!profile.satisfies(null));
    assert(!profile.satisfies(["graph", "graph"]));
    assert(!profile.satisfies(["graph", "vector"]));
    assert(!profile.satisfies(["graph", "unknown"]));
    auto copy = profile;
    assert(copy.add(DataModel.vector));
    assert(copy.satisfies(["vector", "graph"]));
    assert(!profile.supports("vector"));
    DataCapabilities all;
    foreach (model; EnumMembers!DataModel) {
        assert(all.add(model));
        assert(all.supports(model));
    }
}
