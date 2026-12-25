module neko.data.metadata;

import neko.data.products : DataProductId;
import uim.foundation.errors : ValidationResult;
import std.string : strip;

/// Business metadata, not a duplicate of EMF model descriptors.
struct MetadataEntry
{
    DataProductId productId;
    string key;
    string value;
}

interface MetadataRegistry
{
    ValidationResult put(MetadataEntry entry);
    MetadataEntry[] list(DataProductId productId);
}

/// Instance-local adapter; callers must serialize concurrent access.
final class InMemoryMetadataRegistry : MetadataRegistry
{
    private MetadataEntry[] entries;

    override ValidationResult put(MetadataEntry entry)
    {
        ValidationResult report;
        if (!entry.productId.isAssigned)
            report.addError("metadata.product.required", "productId", "Product required");
        if (entry.key.strip.length == 0)
            report.addError("metadata.key.required", "key", "Key required");
        if (!report.isValid)
            return report;
        foreach (ref existing; entries)
        {
            if (existing.productId == entry.productId && existing.key == entry.key)
            {
                existing = entry;
                return report;
            }
        }
        entries ~= entry;
        return report;
    }

    override MetadataEntry[] list(DataProductId productId)
    {
        MetadataEntry[] result;
        if (!productId.isAssigned)
            return result;
        foreach (entry; entries)
            if (entry.productId == productId)
                result ~= entry;
        return result;
    }
}

unittest
{
    MetadataRegistry registry = new InMemoryMetadataRegistry;
    auto a = DataProductId.fromValue("000123");
    auto b = DataProductId.fromValue("123");
    assert(!registry.put(MetadataEntry.init).isValid);
    assert(!registry.put(MetadataEntry(a, " ", "invalid")).isValid);
    assert(registry.put(MetadataEntry(a, "domain", "logistics")).isValid);
    assert(registry.put(MetadataEntry(b, "domain", "finance")).isValid);
    assert(registry.put(MetadataEntry(a, "domain", "inventory")).isValid);
    auto snapshot = registry.list(a);
    assert(snapshot.length == 1 && snapshot[0].value == "inventory");
    snapshot[0].value = "changed";
    assert(registry.list(a)[0].value == "inventory");
    assert(registry.list(b)[0].value == "finance");
    assert(registry.list(DataProductId.init).length == 0);
}
