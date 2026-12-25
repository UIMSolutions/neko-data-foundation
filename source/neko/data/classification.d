module neko.data.classification;

import neko.data.products : DataProductId;
import uim.foundation.core.datatypes.identifiers.typed : StringId;
import uim.foundation.errors : ValidationResult;
import std.string : strip;

alias ClassificationSchemeId = StringId!"NekoClassificationScheme";

struct ClassificationScheme
{
    ClassificationSchemeId id;
    string version_;
    string[] labels;
}

struct DataClassification
{
    DataProductId productId;
    ClassificationSchemeId schemeId;
    string schemeVersion;
    string label;
}

/// Validates vocabulary membership only, never grants access.
ValidationResult validateClassification(DataClassification assignment,
    ClassificationScheme scheme)
{
    ValidationResult report;
    if (!assignment.productId.isAssigned)
        report.addError("classification.product.required", "productId", "Product required");
    if (!scheme.id.isAssigned || !assignment.schemeId.isAssigned ||
        assignment.schemeId != scheme.id)
        report.addError("classification.scheme.invalid", "schemeId", "Matching scheme required");
    if (scheme.version_.strip.length == 0 || assignment.schemeVersion != scheme.version_)
        report.addError("classification.version.invalid", "schemeVersion", "Matching version required");
    bool found;
    foreach (i, label; scheme.labels)
    {
        if (label.strip.length == 0)
            report.addError("classification.label.empty", "labels", "Empty scheme label");
        foreach (previous; scheme.labels[0 .. i])
            if (previous == label)
                report.addError("classification.label.duplicate", "labels", "Duplicate scheme label");
        if (label == assignment.label)
            found = true;
    }
    if (!found || assignment.label.strip.length == 0)
        report.addError("classification.label.unknown", "label", "Known label required");
    return report;
}

unittest
{
    auto scheme = ClassificationScheme(ClassificationSchemeId.fromValue("example"),
        "1", ["public", "restricted"]);
    auto assignment = DataClassification(DataProductId.fromValue("000123"),
        scheme.id, "1", "restricted");
    assert(validateClassification(assignment, scheme).isValid);
    assignment.label = "unknown";
    assert(!validateClassification(assignment, scheme).isValid);
    assignment.label = "restricted";
    assignment.schemeVersion = "2";
    assert(!validateClassification(assignment, scheme).isValid);
    assignment.schemeVersion = "1";
    scheme.labels ~= "restricted";
    assert(!validateClassification(assignment, scheme).isValid);
    assert(!validateClassification(DataClassification.init, ClassificationScheme.init).isValid);
}
