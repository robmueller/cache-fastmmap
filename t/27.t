use strict;
use warnings;
use Test::More tests => 6;
use Cache::FastMmap;

# On quadmath builds log(4096)/log(2) can be just below 12.
# Check the size and that a value larger than half a page fits.
my $cache = Cache::FastMmap->new(
  page_size => '4k', num_pages => 11, init_file => 1, serializer => '',
);
is($cache->{page_size}, 4096, '4k stays at exactly 4096 bytes');
my $value = 'x' x 3086;
ok($cache->set('small', $value), 'store 3086 bytes on a 4k page');
is($cache->get('small'), $value, 'read back the full value');

for my $size (8191, 8192) {
  my $c = Cache::FastMmap->new(
    page_size => $size, num_pages => 1, init_file => 1,
  );
  is($c->{page_size}, $size == 8191 ? 4096 : 8192, "round down $size bytes");
}

my $derived = Cache::FastMmap->new(
  cache_size => 3 * 8192 - 1, num_pages => 3, init_file => 1,
);
is($derived->{page_size}, 4096, 'round down a fractional size per page');
