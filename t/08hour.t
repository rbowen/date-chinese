use strict;
use warnings;
use utf8;
use Test::More;

binmode Test::More->builder->$_, ':encoding(UTF-8)' for qw(output failure_output todo_output);

use Date::Chinese ();

# Issue #3: hour_ganzhi($day, $month, $year, $hour), the twelve
# double-hours. 1 October 1949 is a 甲子 day (#2).

my @branch_hanzi = qw( 子 丑 寅 卯 辰 巳 午 未 申 酉 戌 亥 );

TODO: {
    local $TODO = 'Issue #3: hour_ganzhi()';
    todo_skip 'hour_ganzhi() is not written yet', 1 unless Date::Chinese->can('hour_ganzhi');
    Date::Chinese->import('hour_ganzhi');

    is( hour_ganzhi( 1, 10, 1949, 0.5 )->{hanzi}, '甲子', 'a 甲 day: 00:30 is 甲子' );
    is( hour_ganzhi( 1, 10, 1949, 1 )->{hanzi},   '乙丑', '01:00 starts the 丑 hour, 乙丑' );
    is( hour_ganzhi( 1, 10, 1949, 13 )->{hanzi},  '辛未', '13:00 is 辛未' );
    is( hour_ganzhi( 1, 10, 1949, 22 )->{hanzi},  '乙亥', '22:00 is 乙亥' );
    is( hour_ganzhi( 2, 10, 1949, 0.5 )->{hanzi}, '丙子', 'an 乙 day: 00:30 is 丙子' );
    is( hour_ganzhi( 6, 10, 1949, 0.5 )->{hanzi}, '甲子', 'a 己 day: 00:30 is 甲子 again' );

    # Every hour gets the right branch: 子 is 23:00 to 01:00, then two hours each
    my @wrong;
    for my $h ( 0 .. 23 ) {
        my $want = $branch_hanzi[ int( ( $h + 1 ) / 2 ) % 12 ];
        my $got  = hour_ganzhi( 20, 12, 2026, $h )->{branch_hanzi};
        push @wrong, "$h:00 ($got, want $want)" unless $got eq $want;
    }
    is_deeply( \@wrong, [], 'every hour of the day has the right branch' );
    is( hour_ganzhi( 20, 12, 2026, 23.5 )->{branch_hanzi}, '子', '23:30 is a 子 hour' );
    is( hour_ganzhi( 20, 12, 2026, 2.99 )->{branch_hanzi}, '丑', '02:59 is still 丑' );

    # Errors
    for my $bad ( 24, -1, 'noon', undef ) {
        my $show = defined $bad ? "'$bad'" : 'undef';
        eval { hour_ganzhi( 20, 12, 2026, $bad ) };
        like( $@, qr/^Hour must be a number from 0 up to 24, not \Q$show\E at \Q$0\E line \d+/, "hour $show croaks" );
    }
    eval { hour_ganzhi( 20, 12, 2026 ) };
    like( $@, qr/^hour_ganzhi\(\) takes a day, a month, a year and an hour at /, 'no hour croaks' );
}

done_testing();
