/// Transport-independent data foundation entry point.
module neko.data;

unittest
{
    static assert(__traits(compiles, { import neko.data; }));
}


public import neko.data.products;

public import neko.data.contracts;

public import neko.data.metadata;

public import neko.data.catalog;

public import neko.data.classification;

public import neko.data.ownership;

public import neko.data.capabilities;
