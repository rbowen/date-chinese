use strict;
use warnings;
use utf8;
use Test::More;

binmode Test::More->builder->$_, ':encoding(UTF-8)' for qw(output failure_output todo_output);

use Date::Chinese ();

# Issue #2: day_ganzhi($day, $month, $year), the sixty-day count.
# The anchor, 1 October 1949 as a 甲子 day, must be confirmed in two
# sources before the code is written (see the issue).

sub floor_div {
    my ( $a, $b ) = @_;
    my $q = int( $a / $b );
    $q-- if $q * $b > $a;
    return $q;
}

# Rata Die (day 1 is 1 January, 1 AD), by Hinnant's days_from_civil
sub rd {
    my ( $d, $m, $y ) = @_;
    $y -= 1 if $m <= 2;
    my $era = floor_div( $y, 400 );
    my $yoe = $y - $era * 400;
    my $doy = int( ( 153 * ( $m > 2 ? $m - 3 : $m + 9 ) + 2 ) / 5 ) + $d - 1;
    return $era * 146097 + $yoe * 365 + int( $yoe / 4 ) - int( $yoe / 100 ) + $doy - 305;
}

TODO: {
    local $TODO = 'Issue #2: day_ganzhi()';
    todo_skip 'day_ganzhi() is not written yet', 1 unless Date::Chinese->can('day_ganzhi');
    Date::Chinese->import('day_ganzhi');

    my $a = day_ganzhi( 1, 10, 1949 );
    is( $a->{hanzi}, '甲子', '1 October 1949 is a 甲子 day' );
    is( $a->{index}, 1,      '... index 1' );
    is( $a->{name_ascii}, 'jia-zi', '... jia-zi' );
    is( $a->{animal}, 'rat', '... the branch animal is there too' );

    is( day_ganzhi( 2,  10, 1949 )->{hanzi}, '乙丑', 'the next day is 乙丑' );
    is( day_ganzhi( 30,  9, 1949 )->{hanzi}, '癸亥', 'the day before is 癸亥, index 60' );
    is( day_ganzhi( 30, 11, 1949 )->{hanzi}, '甲子', '60 days later is 甲子 again' );

    # The count against an independent day number, over a long range
    my $anchor = rd( 1, 10, 1949 );
    my @wrong;
    for my $date ( [ 28, 2, 2024 ], [ 29, 2, 2024 ], [ 1, 3, 2024 ], [ 31, 12, 1999 ], [ 1, 1, 2000 ],
        [ 1, 1, 1 ], [ 31, 12, 0 ], [ 1, 1, -500 ], [ 15, 10, 1582 ], [ 20, 12, 2026 ], [ 31, 12, 9999 ] ) {
        my $want = ( rd(@$date) - $anchor ) % 60 + 1;
        my $got  = day_ganzhi(@$date)->{index};
        push @wrong, join( '-', reverse @$date ) . " ($got, want $want)" unless $got == $want;
    }
    is_deeply( \@wrong, [], 'leap days, month and year ends, years before 1 AD, and far dates count right' );

    my @step;
    my ( $d, $m, $y, $prev ) = ( 1, 1, 2024, undef );
    for ( 1 .. 366 ) {
        my $i = day_ganzhi( $d, $m, $y )->{index};
        push @step, "$y-$m-$d" if defined $prev && $i != $prev % 60 + 1;
        $prev = $i;
        $d++;
        if ( $d > ( 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 )[ $m - 1 ] ) { $d = 1; $m++ }
    }
    is_deeply( \@step, [], 'every day of 2024 is one step on from the day before' );

    # Errors
    eval { day_ganzhi( 30, 2, 2001 ) };
    like( $@, qr/^Not a valid date \(day, month, year\): '30', '2', '2001' at \Q$0\E line \d+/, 'not a real date croaks' );
    eval { day_ganzhi( 1, 1 ) };
    like( $@, qr/^day_ganzhi\(\) takes a day, a month and a year at /, 'two numbers croak' );
    eval { day_ganzhi( 'x', 1, 2001 ) };
    like( $@, qr/^Not a valid date/, 'a word croaks' );
}

done_testing();
