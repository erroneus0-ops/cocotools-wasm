/*
lw_bitvector.h

Copyright © 2010 William Astle

This file is part of LWTOOLS.

LWTOOLS is free software: you can redistribute it and/or modify it under the
terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version.

This program is distributed in the hope that it will be useful, but WITHOUT
ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
more details.

You should have received a copy of the GNU General Public License along with
this program. If not, see <http://www.gnu.org/licenses/>.

This is a "generic" bitvector implementation that spreads the flags across
as many integer types as possible.

*/

#ifndef ___lw_bitvector_h_seen___
#define ___lw_bitvector_h_seen___

#include <limits.h>

#define LW_BITVECTOR_BASETYPE unsigned int

#define LW_BITVECTOR_BITSPER (sizeof(LW_BITVECTOR_BASETYPE) * CHAR_BIT)
#define LW_BITVECTOR_NPARTS(nflags) (((nflags) + LW_BITVECTOR_BITSPER - 1) / LW_BITVECTOR_BITSPER)
#define LW_BITVECTOR(nflags) struct { LW_BITVECTOR_BASETYPE bvd[LW_BITVECTOR_NPARTS(nflags)]; }
#define LW_BITVECTOR_INITIALIZER(nflags) (LW_BITVECTOR(nflags)){ 0 }

#define LW_BITVECTOR_ISSET(bv, flag) ((bv).bvd[(flag) / LW_BITVECTOR_BITSPER] & ((LW_BITVECTOR_BASETYPE)1 << ((flag) % LW_BITVECTOR_BITSPER)))
#define LW_BITVECTOR_SET(bv, flag) do {(bv).bvd[(flag) / LW_BITVECTOR_BITSPER] |= ((LW_BITVECTOR_BASETYPE)1 << ((flag) % LW_BITVECTOR_BITSPER));} while (0)
#define LW_BITVECTOR_CLEAR(bv, flag) do {(bv).bvd[(flag) / LW_BITVECTOR_BITSPER] &= ~((LW_BITVECTOR_BASETYPE)1 << ((flag) % LW_BITVECTOR_BITSPER));} while (0)
#define LW_BITVECTOR_ASSIGN(dest, src, nparts) do { int ___bvs = LW_BITVECTOR_NPARTS(nparts); for (int ___i = 0; ___i < ___bvs; ___i++) { (dest).bvd[___i] = (src).bvd[___i]; }} while (0)

#ifdef ___lw_bitvector_c_seen___

#endif /* def ___lw_bitvector_c_seen___ */

#endif /* ___lw_bitvector_h_seen___ */
