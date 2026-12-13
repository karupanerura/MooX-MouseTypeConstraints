use strict;
use warnings;

use Test::More;

eval q{
    package Foo;

    use Mouse::Util::TypeConstraints;

    coerce class_type('Foo')
        => from 'Int'
        => via { Foo->new(bar => @_) };

    use Moo;
    use MooX::MouseTypeConstraints;

    has bar => (
        is  => 'ro',
        isa => 'Int',
    );

    package Bar;

    use MooX::MouseTypeConstraints;
    use Moo;

    has foo => (
        is     => 'ro',
        isa    => 'Foo',
        coerce => 1,
    );

    package Baz;

    use MooX::MouseTypeConstraints;
    use Moo;

    has foo => (
        is  => 'ro',
        isa => 'Foo',
    );
};
is $@, '', 'should not fail when declaring';

eval {
    my $foo = Foo->new(bar => 1);
    my $bar = Bar->new(foo => $foo);
};
is $@, '', 'should not fail to construct';

my $bar = eval { Bar->new(foo => 1) };
is $@, '', 'should not fail to construct with coerce target type';
isa_ok $bar && $bar->foo, 'Foo', 'coerced value should be stored';
is $bar && $bar->foo->bar, 1, 'coerced value should be built from the original value';

eval {
    my $baz = Baz->new(foo => 1);
};
isnt $@, '', 'should fail to construct with coerce target type without coerce => 1';
note $@;

eval {
    my $foo = Foo->new(bar => 1);
    my $baz = Baz->new(foo => $foo);
};
is $@, '', 'should not fail to construct without coerce => 1 with a valid value';

eval {
    my $bar = Bar->new(foo => 'foo');
};
isnt $@, '', 'should fail to construct with invalid Foo';
note $@;

# Regression test: coercing a value for a type that has no coercion
# rules defined (such as Int) must not flip has_coercion on the shared
# type object, or later subtype coercion definitions in the same
# process would fail.
eval q{
    package Qux;

    use Moo;
    use MooX::MouseTypeConstraints;

    has n => (
        is     => 'ro',
        isa    => 'Int',
        coerce => 1,
    );
};
is $@, '', 'should not fail when declaring an Int attribute with coerce => 1';

eval {
    my $qux = Qux->new(n => 42);
    is $qux->n, 42, 'valid Int value should be stored as-is';
};
is $@, '', 'should not fail to construct with a valid Int';

eval {
    Qux->new(n => 'not-a-number');
};
isnt $@, '', 'should fail to construct with an invalid Int';
note $@;

eval q{
    package main;

    use Mouse::Util::TypeConstraints;

    subtype 'MyIntA' => as 'Int';
    coerce 'MyIntA'
        => from 'Str'
        => via { length $_ };

    subtype 'MyIntB' => as 'Int';
    coerce 'MyIntB'
        => from 'Str'
        => via { length $_ };
};
is $@, '', 'defining coercions on Int subtypes should still work';

done_testing;
