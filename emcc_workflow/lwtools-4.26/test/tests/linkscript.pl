#!/usr/bin/env perl
#
# these tests check link script directives that affect the output
# headers; stacksize must reach the data size of an OS9 module.

$lwasm = './lwasm/lwasm';
$lwlink = './lwlink/lwlink';

$tf = ".asmtmp.$$.stacksize";
open H, ">$tf.asm";
print H " section main\n export start\nstart rts\n endsection\n section bss\n rmb 16\n endsection\n";
close H;
open H, ">$tf.scr";
print H "section main\nsection bss,bss\nstacksize 0300\nentry start\n";
close H;

$r = `$lwasm --format=obj -o $tf.o $tf.asm 2>&1`;
$r .= `$lwlink --format=os9 --script=$tf.scr -o $tf.mod $tf.o 2>&1`;
$got = '';
if (open H, "<$tf.mod")
{
	binmode H;
	local $/;
	$mod = <H>;
	close H;
	# M$Mem is the big endian word at offset 11 of the module header
	$got = unpack('H*', substr($mod, 11, 2));
}
unlink "$tf.asm", "$tf.scr", "$tf.o", "$tf.mod";

# 16 bytes of bss plus a 0300 stack
if ($got eq '0310')
{
	print "stacksize PASS\n";
}
else
{
	$r =~ s/\s+/ /g;
	print "stacksize FAIL (got $got want 0310 $r)\n";
}
