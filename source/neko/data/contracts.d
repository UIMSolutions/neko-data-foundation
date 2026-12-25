module neko.data.contracts;

import neko.data.products : DataProductId;
import uim.foundation.core.datatypes.identifiers.typed : StringId;
import uim.foundation.errors : ValidationResult;
import std.string : strip;

alias DataContractId = StringId!"NekoDataContract";

/// Reference to an external schema; schema interpretation belongs to adapters.
struct DataContract
{
    DataContractId id;
    DataProductId productId;
    string version_;
    string schemaReference;
    string schemaFormat;
}

ValidationResult validateContract(DataContract contract)
{
    ValidationResult report;
    if (!contract.id.isAssigned)
        report.addError("contract.id.required", "id", "Contract identifier required");
    if (!contract.productId.isAssigned)
        report.addError("contract.product.required", "productId", "Product identifier required");
    if (contract.version_.strip.length == 0)
        report.addError("contract.version.required", "version", "Version required");
    if (contract.schemaReference.strip.length == 0)
        report.addError("contract.schema.required", "schemaReference", "Schema reference required");
    if (contract.schemaFormat.strip.length == 0)
        report.addError("contract.format.required", "schemaFormat", "Schema format required");
    return report;
}

unittest
{
    DataContract contract;
    assert(!validateContract(contract).isValid);
    contract.id = DataContractId.fromValue("inventory-contract");
    contract.productId = DataProductId.fromValue("000123");
    contract.version_ = "1.0.0";
    contract.schemaReference = "inventory.schema.json";
    contract.schemaFormat = "application/schema+json";
    assert(validateContract(contract).isValid);
    contract.schemaReference = " ";
    assert(!validateContract(contract).isValid);
    static assert(!is(DataContractId == DataProductId));
}
