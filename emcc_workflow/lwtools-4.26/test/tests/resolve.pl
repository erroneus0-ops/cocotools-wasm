#!/usr/bin/env perl
#
# these tests exercise how instruction sizes settle when many lines
# depend on one another: a long run of program counter relative
# references to labels defined later, the mirror image referring back,
# and a conditional whose value needs those sizes while the source is
# still being read. the expected bytes are worked out here from the
# addressing rules, so the test does not depend on the assembler agreeing
# with itself.

$lwasm = './lwasm/lwasm';

sub run
{
	my ($name, $src, $want) = @_;
	my $tf = ".asmtmp.$$.$name";
	open H, ">$tf.asm"; print H $src; close H;
	my $r = `$lwasm --format=raw --pragma=noforwardrefmax -o $tf.bin $tf.asm 2>&1`;
	my $got = '';
	if (open H, "<$tf.bin")
	{
		binmode H;
		local $/;
		$got = unpack('H*', <H>);
		close H;
	}
	unlink "$tf.asm", "$tf.bin";
	if ($got eq $want)
	{
		print "$name PASS\n";
	}
	else
	{
		$r =~ s/\s+/ /g;
		print "$name FAIL (got " . substr($got, 0, 40) . " want " . substr($want, 0, 40) . " $r)\n";
	}
}

# 300 leax tN,pcr followed by the 300 one byte targets: every offset is
# over 127 so each reference is the four byte form 30 8D hhll
$n = 300;
$src = " org 0\n";
$src .= " leax t$_,pcr\n" for (1 .. $n);
$src .= "t$_ fcb $_\n" for (1 .. $n);
$want = '';
for $i (1 .. $n)
{
	$off = (4 * $n + $i - 1) - (4 * ($i - 1) + 4);
	$want .= sprintf("308d%04x", $off & 0xffff);
}
$want .= sprintf("%02x", $_ & 0xff) for (1 .. $n);
run('forward', $src, $want);

# the targets first, then 300 references back to them; the first
# references reach less than 128 bytes back and take the three byte form
$src = " org 0\n";
$src .= "t$_ fcb $_\n" for (1 .. $n);
$src .= " leax t$_,pcr\n" for (1 .. $n);
$want = '';
$want .= sprintf("%02x", $_ & 0xff) for (1 .. $n);
$addr = $n;
for $i (1 .. $n)
{
	$o8 = ($i - 1) - ($addr + 3);
	if ($o8 >= -128)
	{
		$want .= sprintf("308c%02x", $o8 & 0xff);
		$addr += 3;
	}
	else
	{
		$o16 = ($i - 1) - ($addr + 4);
		$want .= sprintf("308d%04x", $o16 & 0xffff);
		$addr += 4;
	}
}
run('backward', $src, $want);

# ten short forward references, then a condition on the distance covered:
# it is 30 bytes once the references are known to be three bytes each, so
# the byte inside the conditional must not appear
$src = " org 0\nstart\n";
$src .= " leax tgt,pcr\n" for (1 .. 10);
$src .= "tgt fcb \$55\n";
$src .= " ifgt tgt-start-35\n fcb \$ee\n endc\n";
$src .= " ifeq tgt-start-30\n fcb \$aa\n endc\n";
$want = '';
$want .= sprintf("308c%02x", (30 - (3 * $_)) & 0xff) for (1 .. 10);
$want .= '55aa';
run('condition', $src, $want);
