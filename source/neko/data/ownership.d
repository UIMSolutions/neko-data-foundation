module neko.data.ownership;

import neko.data.products : DataOwnerId, DataProductDescriptor, validate;
import uim.foundation.errors : ValidationResult;
import std.string : strip;

struct DataOwnerDescriptor
{
    DataOwnerId id;
    string name;
    string organizationReference;
    bool active;
}

/// Directory lookup, independent of identity provider and authorization.
interface DataOwnerDirectory
{
    bool find(DataOwnerId id, out DataOwnerDescriptor owner);
}

ValidationResult validateOwner(DataOwnerDescriptor owner)
{
    ValidationResult report;
    if (!owner.id.isAssigned)
        report.addError("owner.id.required", "id", "Owner identifier required");
    if (owner.name.strip.length == 0)
        report.addError("owner.name.required", "name", "Owner name required");
    if (owner.organizationReference.strip.length == 0)
        report.addError("owner.organization.required", "organizationReference", "Organization reference required");
    return report;
}

ValidationResult validateOwnership(DataProductDescriptor product, DataOwnerDirectory directory)
{
    auto report = validate(product);
    if (!report.isValid)
        return report;
    DataOwnerDescriptor owner;
    if (directory is null || !directory.find(product.ownerId, owner))
        report.addError("ownership.owner.missing", "ownerId", "Known owner required");
    else if (owner.id != product.ownerId || !validateOwner(owner).isValid || !owner.active)
        report.addError("ownership.owner.invalid", "ownerId", "Valid active owner required");
    return report;
}

/// Instance-local reference adapter; caller serializes access.
final class InMemoryDataOwnerDirectory : DataOwnerDirectory
{
    private DataOwnerDescriptor[DataOwnerId] owners;

    ValidationResult put(DataOwnerDescriptor owner)
    {
        auto report = validateOwner(owner);
        if (report.isValid)
            owners[owner.id] = owner;
        return report;
    }

    override bool find(DataOwnerId id, out DataOwnerDescriptor owner)
    {
        if (!id.isAssigned)
            return false;
        auto found = id in owners;
        if (found is null)
            return false;
        owner = *found;
        return true;
    }
}

unittest
{
    import neko.data.products : DataProductId;
    auto directory = new InMemoryDataOwnerDirectory;
    auto owner = DataOwnerDescriptor(DataOwnerId.fromValue("team-logistics"),
        "Logistics", "org/logistics", true);
    auto product = DataProductDescriptor(DataProductId.fromValue("000123"),
        owner.id, "Inventory", "", "1");
    assert(!directory.put(DataOwnerDescriptor.init).isValid);
    assert(!validateOwnership(product, directory).isValid);
    assert(!validateOwnership(product, null).isValid);
    assert(directory.put(owner).isValid);
    assert(validateOwnership(product, directory).isValid);
    DataOwnerDescriptor snapshot;
    assert(directory.find(owner.id, snapshot));
    snapshot.active = false;
    assert(validateOwnership(product, directory).isValid);
    owner.active = false;
    assert(directory.put(owner).isValid);
    assert(!validateOwnership(product, directory).isValid);
}
