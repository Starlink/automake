#! /bin/sh
# Copyright (C) 2026 Free Software Foundation, Inc.
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 3, or (at your option)
# any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

# Starlink-specific: a call to a Starlink link script, `X_link` or
# `X_link_adam`, in LDADD or LIBADD is not a dependency, with or without
# arguments to the script.

required='libtoolize'
. test-init.sh

cat >> configure.ac << 'END'
AC_PROG_CC
AM_PROG_AR
LT_INIT
END

cat > Makefile.am << 'END'
lib_LTLIBRARIES = libfoo.la
libfoo_la_SOURCES = foo.c
libfoo_la_LIBADD = libbar.la `cnf_link` `ems_link Conly` \
	`ast_link -ems` `kaplibs_link_adam -nogrf -noast` \
	`$(srcdir)/one_link_adam` -lm
noinst_LTLIBRARIES = libbar.la
libbar_la_SOURCES = bar.c

bin_PROGRAMS = prog
prog_SOURCES = prog.c
prog_LDADD = libfoo.la `pgplot_link -star` `chr_link`
END

libtoolize
$ACLOCAL
$AUTOMAKE --add-missing

# Real libraries remain dependencies.
grep '^libfoo_la_DEPENDENCIES = libbar.la *$' Makefile.in
grep '^prog_DEPENDENCIES = libfoo.la *$' Makefile.in

# Nothing from the link-script calls is a dependency.
sed -n '/_DEPENDENCIES =/,/[^\\]$/p' Makefile.in > deps
cat deps
$FGREP '`' deps && exit 1
$FGREP 'Conly' deps && exit 1
$FGREP '_link' deps && exit 1

:
