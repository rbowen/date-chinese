use strict;
use warnings;
use utf8;
use Test::More;

binmode Test::More->builder->$_, ':encoding(UTF-8)' for qw(output failure_output todo_output);

use Date::Chinese ();

# Issue #1: ganzhi($year), the year's full name in the sixty-year cycle.

my @stem_pinyin   = qw( jiǎ yǐ bǐng dīng wù jǐ gēng xīn rén guǐ );
my @stem_hanzi    = qw( 甲 乙 丙 丁 戊 己 庚 辛 壬 癸 );
my @branch_pinyin = qw( zǐ chǒu yín mǎo chén sì wǔ wèi shēn yǒu xū hài );
my @branch_hanzi  = qw( 子 丑 寅 卯 辰 巳 午 未 申 酉 戌 亥 );

TODO: {
    local $TODO = 'Issue #1: ganzhi()';
    todo_skip 'ganzhi() is not written yet', 1 unless Date::Chinese->can('ganzhi');
    Date::Chinese->import('ganzhi');

    is_deeply(
        ganzhi(2026),
        {
            index         => 43,
            stem          => 3,
            branch        => 7,
            stem_pinyin   => 'bǐng',
            branch_pinyin => 'wǔ',
            stem_hanzi    => '丙',
            branch_hanzi  => '午',
            name          => 'bǐng-wǔ',
            name_ascii    => 'bing-wu',
            hanzi         => '丙午',
            element       => 'fire',
            yinyang       => 'yang',
            animal        => 'horse',
        },
        'ganzhi(2026): the whole hash'
    );

    is( ganzhi(1984)->{hanzi}, '甲子', '1984 is 甲子' );
    is( ganzhi(1984)->{index}, 1,      '... the first of the cycle' );
    is( ganzhi(1983)->{index}, 60,     '1983 is the last, 癸亥' );
    is( ganzhi(1983)->{hanzi}, '癸亥', '... 癸亥' );
    is( ganzhi(2024)->{hanzi}, '甲辰', '2024 is 甲辰, the wood dragon' );
    is( ganzhi(2025)->{hanzi}, '乙巳', '2025 is 乙巳' );
    is( ganzhi(2025)->{yinyang}, 'yin', '... yin wood' );
    is( ganzhi(2025)->{name_ascii}, 'yi-si', '... yi-si' );

    # Every year agrees with yearofthe(), and with the stem and branch tables
    my @wrong;
    for my $year ( -3000 .. 5000 ) {
        my $g = ganzhi($year);
        my $n = ( $year - 4 ) % 60;
        my $ok = $g->{index} == $n + 1
          && $g->{stem} == $n % 10 + 1
          && $g->{branch} == $n % 12 + 1
          && $g->{stem_hanzi} eq $stem_hanzi[ $n % 10 ]
          && $g->{branch_hanzi} eq $branch_hanzi[ $n % 12 ]
          && $g->{stem_pinyin} eq $stem_pinyin[ $n % 10 ]
          && $g->{branch_pinyin} eq $branch_pinyin[ $n % 12 ]
          && $g->{yinyang} eq ( $n % 2 ? 'yin' : 'yang' )
          && Date::Chinese::yearofthe($year) eq "Year of the $g->{animal}, $g->{element}";
        push @wrong, $year unless $ok;
    }
    is_deeply( \@wrong, [], 'every year from -3000 to 5000 agrees with the tables and with yearofthe()' );

    is_deeply( ganzhi(2026 + 60), ganzhi(2026), 'the cycle repeats every 60 years' );
    is_deeply( ganzhi('2026'), ganzhi(2026), 'a digit string works' );

    # A fresh hash each time
    my $g = ganzhi(2026);
    $g->{animal} = 'unicorn';
    is( ganzhi(2026)->{animal}, 'horse', 'changing the result does not change the next one' );

    # Not exported by default
    ok( eval q{ package Default::Import; use Date::Chinese; !__PACKAGE__->can('ganzhi') }, 'ganzhi is not exported by default' );

    # Errors, the same as yearofthe()
    eval { ganzhi('next year') };
    like( $@, qr/^Year must be an integer, not 'next year' at \Q$0\E line \d+/, 'a bad year croaks' );
    eval { ganzhi() };
    like( $@, qr/^ganzhi\(\) takes one year at /, 'no year croaks' );
}

done_testing();
