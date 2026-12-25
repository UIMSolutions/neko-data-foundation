module neko.data.catalog;

import neko.data.products : DataProductDescriptor, DataProductId, validate;
import neko.data.contracts : DataContract, validateContract;
import neko.data.metadata : MetadataEntry, MetadataRegistry, InMemoryMetadataRegistry;
import uim.foundation.errors : ValidationResult;
import std.algorithm.searching : canFind;

struct DataCatalogEntry
{
    DataProductDescriptor product;
    DataContract[] contracts;
    MetadataEntry[] metadata;
}

interface DataCatalog
{
    ValidationResult putProduct(DataProductDescriptor product);
    ValidationResult putContract(DataContract contract);
    ValidationResult putMetadata(MetadataEntry entry);
    DataCatalogEntry[] search(string nameFragment);
}

/// Reference adapter, instance-local and not thread-safe.
final class InMemoryDataCatalog : DataCatalog
{
    private DataProductDescriptor[DataProductId] products;
    private DataContract[] contracts;
    private MetadataRegistry metadata;

    this() { metadata = new InMemoryMetadataRegistry; }

    override ValidationResult putProduct(DataProductDescriptor product)
    {
        auto report = validate(product);
        if (report.isValid)
            products[product.id] = product;
        return report;
    }

    override ValidationResult putContract(DataContract contract)
    {
        auto report = validateContract(contract);
        if (report.isValid && (contract.productId in products) is null)
            report.addError("catalog.product.missing", "productId", "Unknown product");
        if (!report.isValid)
            return report;
        foreach (ref existing; contracts)
        {
            if (existing.id == contract.id && existing.productId != contract.productId)
            {
                report.addError("catalog.contract.owner", "productId", "Contract belongs to another product");
                return report;
            }
        }
        foreach (ref existing; contracts)
            if (existing.id == contract.id && existing.version_ == contract.version_)
            {
                existing = contract;
                return report;
            }
        contracts ~= contract;
        return report;
    }

    override ValidationResult putMetadata(MetadataEntry entry)
    {
        ValidationResult report;
        if (!entry.productId.isAssigned || (entry.productId in products) is null)
        {
            report.addError("catalog.product.missing", "productId", "Unknown product");
            return report;
        }
        return metadata.put(entry);
    }

    override DataCatalogEntry[] search(string nameFragment)
    {
        DataCatalogEntry[] result;
        foreach (product; products)
        {
            if (nameFragment.length && !product.name.canFind(nameFragment))
                continue;
            DataCatalogEntry entry;
            entry.product = product;
            foreach (contract; contracts)
                if (contract.productId == product.id)
                    entry.contracts ~= contract;
            entry.metadata = metadata.list(product.id);
            result ~= entry;
        }
        return result;
    }
}

unittest
{
    import neko.data.products : DataOwnerId;
    import neko.data.contracts : DataContractId;
    DataCatalog catalog = new InMemoryDataCatalog;
    auto id = DataProductId.fromValue("000123");
    auto contract = DataContract(DataContractId.fromValue("inventory"), id,
        "1", "inventory.json", "application/schema+json");
    assert(!catalog.putContract(contract).isValid);
    assert(!catalog.putMetadata(MetadataEntry(id, "domain", "logistics")).isValid);
    assert(catalog.putProduct(DataProductDescriptor(id,
        DataOwnerId.fromValue("team"), "Inventory", "", "1")).isValid);
    assert(catalog.putContract(contract).isValid);
    contract.version_ = "2";
    assert(catalog.putContract(contract).isValid);
    assert(catalog.putMetadata(MetadataEntry(id, "domain", "logistics")).isValid);
    auto found = catalog.search("Invent");
    assert(found.length == 1 && found[0].contracts.length == 2);
    assert(found[0].metadata.length == 1);
    found[0].contracts[0].schemaReference = "changed";
    assert(catalog.search("Invent")[0].contracts[0].schemaReference == "inventory.json");
    assert(catalog.search("Finance").length == 0);
}
