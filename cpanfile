requires 'B::Hooks::EndOfScope';
requires 'Mouse::Util::TypeConstraints';
requires 'perl', '5.008001';

on configure => sub {
    requires 'Module::Build::Tiny', '0.035';
};

on test => sub {
    # Obtaining coercions from a type object via `coerce => 1` was
    # introduced in Moo 1.006000.
    requires 'Moo', '1.006000';
    requires 'Test::More', '0.98';
};
