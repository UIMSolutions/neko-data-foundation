module neko.data.products;

import uim.foundation.core.datatypes.identifiers.typed : StringId;
import uim.foundation.errors : ValidationResult;
import std.string : strip;

alias DataProductId = StringId!"NekoDataProduct";
alias DataOwnerId = StringId!"NekoDataOwner";

/// Catalog metadata only; does not contain product payloads.
struct DataProductDescriptor
{
    DataProductId id;
    DataOwnerId ownerId;
    string name;
    string description;
    string version_;
}

ValidationResult validate(DataProductDescriptor product)
{
    ValidationResult report;
    if (!product.id.isAssigned)
        report.addError("product.id.required", "id", "Product identifier required");
    if (!product.ownerId.isAssigned)
        report.addError("product.owner.required", "ownerId", "Owner required");
    if (product.name.strip.length == 0)
        report.addError("product.name.required", "name", "Name required");
    if (product.version_.strip.length == 0)
        report.addError("product.version.required", "version", "Version required");
    return report;
}

unittest
{
    DataProductDescriptor product;
    assert(!validate(product).isValid);
    product.id = DataProductId.fromValue("000123");
    product.ownerId = DataOwnerId.fromValue("team-logistics");
    product.name = "Inventory";
    product.version_ = "1.0.0";
    assert(validate(product).isValid);
    assert(product.id.value() == "000123");
    product.name = " ";
    assert(!validate(product).isValid);
    static assert(!is(DataProductId == DataOwnerId));
}
