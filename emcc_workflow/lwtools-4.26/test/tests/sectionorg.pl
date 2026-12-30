#!/usr/bin/env perl
#
# these tests check that the object file writer places each line of a
# section at its own offset, so an ORG that moves backward inside a
# section overwrites the bytes it revisits (the way the Motorola
# structured macros backpatch a branch) rather than appending them.
#
# each case is assembled to an object, linked to a raw image with a
# fixed load address, and the image compared with the expected bytes.

$lwasm = './lwasm/lwasm';
$lwlink = './lwlink/lwlink';

%cases = (
	# a branch emitted with a placeholder offset and patched afterwards
	'backpatch' => [ <<'EOS', '860120031212' . '12c60239' ],
 section code
start lda #1
 bra *+2
S1 equ *-1
 nop
 nop
 nop
L1 ldb #2
MCRTMP equ *
 org S1
 fcb L1-S1-1
 org MCRTMP
 rts
 endsection
EOS

	# an RMB over bytes already placed leaves them alone, and a second
	# instance of the section continues from the high water mark
	'rmbkeeps' => [ <<'EOS', '01aa030405060708090a' ],
 section code
start fcb 1,2,3,4,5,6,7,8
back equ *
 org start+2
 rmb 3
 org back
 fcb 9
 endsection
 section code
 fcb 10
 org start+1
 fcb $AA
 endsection
EOS

	# an RMB under a negative ORG defines symbols at negative offsets from
	# a pointer; it must assemble, keep the symbol value, and add no bytes
	# to its section (code2 at 0200 must stay empty)
	'negrmb' => [ <<'EOS', 'fff0' ],
 section code
 fdb A
 endsection
 section code2
 org -$10
A rmb 2
 endsection
EOS

	# a relocation whose bytes are overwritten by a later line is dropped,
	# while the relocation of the overwriting line survives; the second
	# section is placed at 0200 by the link script
	'staleonly' => [ <<'EOS', '16020001' . '01' . '39' ],
 section code
 import ext
start lbra ext
back equ *
 org start+1
 fdb back-*-2
 org back
 lda #1
 org start+1
 fdb ext
 fcb 1
 endsection
 section code2
 export ext
ext rts
 endsection
EOS
);

foreach $name (sort keys %cases)
{
	($src, $want) = @{ $cases{$name} };
	$tf = ".asmtmp.$$.$name";
	open H, ">$tf.asm"; print H $src; close H;
	open H, ">$tf.scr"; print H "section code load 0100\nsection code2 load 0200\n"; close H;
	
	$r = `$lwasm --format=obj -o $tf.o $tf.asm 2>&1`;
	$r .= `$lwlink --format=raw --script=$tf.scr -o $tf.bin $tf.o 2>&1`;
	$got = '';
	if (open H, "<$tf.bin")
	{
		binmode H;
		local $/;
		$got = unpack('H*', <H>);
		close H;
	}
	unlink "$tf.asm", "$tf.scr", "$tf.o", "$tf.bin";
	
	if ($got eq $want)
	{
		print "$name PASS\n";
	}
	else
	{
		$r =~ s/\s+/ /g;
		print "$name FAIL (got $got want $want $r)\n";
	}
}
