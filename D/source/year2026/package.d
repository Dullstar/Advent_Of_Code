module year2026;

import std.format;
import std.stdio;
import std.file;

import year2026.list2026;

static foreach(d; days2026)
{
    mixin(format("public import year2026.day%02d;", d));
}

bool run_day_2026(int day)
{
    switch (day)
    {
    static foreach(d; days2026)
    {
        mixin(format("case %d:", d));
        mixin(format("return run_2026_day%02d();", d));
    }
    default:
        return false;
    }
    assert(false);
}