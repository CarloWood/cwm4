# CW_OPG_CFLAGS m4 macro -- this file is part of cwm4.
# Copyright (C) 2006, 2010, 2017 Carlo Wood <carlo@alinoe.com>
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2, or (at your option)
# any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 59 Temple Place - Suite 330, Boston, MA
# 02111-1307, USA.
#
# As a special exception, the author gives unlimited permission to copy,
# distribute and modify the configure scripts that are the output of
# by a tool like autoconf when using these macros as input.  You need
# not follow the terms of the GNU General Public License when using or
# distributing such scripts, even though portions of the text of this
# file appears in them. The GNU General Public License (GPL) does govern
# all other use of the material that constitutes the cwm4 project.

dnl CW_OPG_CFLAGS(COMPILE_FLAGS, MAX_ERRORS)
dnl
dnl Add --enable-debug    (DEBUG, DOXYGEN_DEBUG),
dnl     --enable-optimize
dnl and --enable-profile
dnl options.
dnl
dnl This macro sets CFLAGS to include -g (or -ggdb on FreeBSD) when
dnl debugging is required, -O2 when optimization is required and
dnl appropriate warning flags.
dnl
dnl However, if CFLAGS already contains a -g* option then that is used
dnl instead of the default -g (-ggdb). If it contains a -O* option then
dnl that is used instead of -O2. Finally, if options are passed to
dnl the macro, then those are used instead of the default ones.
dnl
dnl COMPILE_FLAGS may contain -g*, -O*, -W* and -std=* options.
dnl Project warning defaults apply only in maintainer mode.
dnl MAX_ERRORS is empty or a positive integer limiting compiler diagnostics.
dnl All compiler probes use C and do not require C++ or libcwd.
dnl
dnl Maintainer mode defaults to debugging without optimization.
dnl Explicit --disable-optimize removes even caller-supplied optimization flags.
dnl Profiling adds -pg to both CFLAGS and LDFLAGS.
dnl
dnl Update CFLAGS and LDFLAGS accordingly.
dnl
dnl Further more, the following macros are set:
dnl
dnl CW_DEBUG_FLAGS   : Any -g* flags.
dnl CW_OPTIMIZE_FLAGS: Any -O* flags.
dnl CW_WARNING_FLAGS : Any -W* flags.
dnl CW_STRIPPED_CFLAGS: Any other flags that were already in CFLAGS,
dnl                     excluding the separately exposed -std=* flag.
dnl CW_STD_FLAG      : An -std=* flag.
dnl CW_MAX_ERRORS_FLAG: The supported compiler flag limiting diagnostics.
dnl
dnl DOXYGEN_DEBUG is DEBUG when debugging is enabled; otherwise it is empty.
dnl DOXYGEN_CWDEBUG is empty because this macro does not enable libcwd.
dnl
AC_DEFUN([CW_OPG_CFLAGS], [dnl
AC_REQUIRE([AC_PROG_CC])
AC_REQUIRE([AC_CANONICAL_HOST])
AC_LANG_PUSH([C])
dnl Containers for the respective options.
m4_pattern_allow([^CW_DEBUG_FLAGS$])
m4_pattern_allow([^CW_OPTIMIZE_FLAGS$])
m4_pattern_allow([^CW_WARNING_FLAGS$])
m4_pattern_allow([^CW_STD_FLAG$])
m4_pattern_allow([^CW_STRIPPED_CFLAGS$])
m4_pattern_allow([^CW_DEFAULT_DEBUG_FLAGS$])
m4_pattern_allow([^CW_MAX_ERRORS_FLAG$])

# Add args to configure
AC_ARG_ENABLE([debug], [AS_HELP_STRING([--enable-debug], [build for debugging @<:@no@:>@])],
  [cw_config_debug=$enableval], [cw_config_debug=])
AC_ARG_ENABLE([optimize], [AS_HELP_STRING([--enable-optimize], [do code optimization @<:@auto@:>@])],
  [cw_config_optimize=$enableval], [cw_config_optimize=])
AC_ARG_ENABLE([profile], [AS_HELP_STRING([--enable-profile], [add profiling code @<:@no@:>@])],
  [cw_config_profile=$enableval], [cw_config_profile=])

# Separate the project defaults into debug, optimization, warning and standard options.
CW_DEBUG_FLAGS=
CW_OPTIMIZE_FLAGS=
CW_WARNING_FLAGS=
CW_STD_FLAG=
CW_STRIPPED_CFLAGS=
cw_project_warnings=
for arg in $1; do
  case "$arg" in
    -g*) CW_DEBUG_FLAGS="$CW_DEBUG_FLAGS $arg" ;;
    -O*) CW_OPTIMIZE_FLAGS="$arg" ;;
    -W*) cw_project_warnings="$cw_project_warnings $arg" ;;
    -std=*) CW_STD_FLAG="$arg" ;;
    *) AC_MSG_WARN([ignoring flag $arg in project compiler flags]) ;;
  esac
done

# Strip possible -g and -O commandline options from CFLAGS.
# Also separate warning and standard options, preserving the remaining flags.
# Ignore Autoconf's implicit -g -O2, but retain all explicit user options.
if test -n "$ac_test_CFLAGS"; then
  cw_user_debug_flags=
  for arg in $CFLAGS; do
    case "$arg" in
      -g*) cw_user_debug_flags="$cw_user_debug_flags $arg" ;;
      -O*) CW_OPTIMIZE_FLAGS="$arg" ;;
      -W*) CW_WARNING_FLAGS="$CW_WARNING_FLAGS $arg" ;;
      -std=*) CW_STD_FLAG="$arg" ;;
      *) CW_STRIPPED_CFLAGS="$CW_STRIPPED_CFLAGS $arg" ;;
    esac
  done
  test -z "$cw_user_debug_flags" || CW_DEBUG_FLAGS="$cw_user_debug_flags"
fi

# Set various defaults, depending on other options.

if test "x$enable_maintainer_mode" = xyes; then
  # --enable-maintainer-mode, set default to --enable-debug.
  test -n "$cw_config_debug" || cw_config_debug=yes
  # --enable-maintainer-mode, set default to --disable-optimize.
  test -n "$cw_config_optimize" || cw_config_optimize=no
  # Choose warning options to use.
  # If not in maintainer mode, use the warning options that were in CFLAGS.
  # Otherwise, use those or, if absent, the options passed to the macro.
  # If neither are given, use the default C warning options.
  if test -z "$CW_WARNING_FLAGS"; then
    CW_WARNING_FLAGS="${cw_project_warnings:--Wall -Wextra}"
  fi
fi

dnl Find out which debugging options we need
case "$host" in
  *freebsd*) CW_DEFAULT_DEBUG_FLAGS=-ggdb ;; dnl FreeBSD needs -ggdb to include sourcefile:linenumber info in its object files.
  *) CW_DEFAULT_DEBUG_FLAGS=-g ;;
esac
# Handle cw_config_debug.
DOXYGEN_DEBUG=
if test "x$cw_config_debug" = xyes; then
  # --enable-debug and no --enable-optimize, set default to --disable-optimize.
  test -n "$cw_config_optimize" || cw_config_optimize=no
  test -n "$CW_DEBUG_FLAGS" || CW_DEBUG_FLAGS="$CW_DEFAULT_DEBUG_FLAGS"
  CW_STRIPPED_CFLAGS="$CW_STRIPPED_CFLAGS -DDEBUG"
  DOXYGEN_DEBUG=DEBUG
fi

# Handle cw_config_optimize; when not explicitly set to "no", use user provided
# optimization flags, or -O2 when nothing was provided.
if test "x$cw_config_optimize" = xno; then
  # Explicit --disable-optimize, strip optimization even from CFLAGS environment variable.
  CW_OPTIMIZE_FLAGS=
else
  test -n "$CW_OPTIMIZE_FLAGS" || CW_OPTIMIZE_FLAGS=-O2
fi
# Handle cw_config_profile.
if test "x$cw_config_profile" = xyes; then
  CW_STRIPPED_CFLAGS="$CW_STRIPPED_CFLAGS -pg"
  LDFLAGS="$LDFLAGS -pg"
fi

dnl Decide at M4 expansion time so invalid or empty limits emit no probes.
CW_MAX_ERRORS_FLAG=
m4_if(m4_bregexp($2, [^[1-9][0-9]*$]), [0], [
AX_CHECK_COMPILE_FLAG([-ferror-limit=$2], [CW_MAX_ERRORS_FLAG="-ferror-limit=$2"], [
  AX_CHECK_COMPILE_FLAG([-fmax-errors=$2], [CW_MAX_ERRORS_FLAG="-fmax-errors=$2"], [], [-Werror])
], [-Werror])
])

# Reassemble CFLAGS with standard, error-limit, debug and optimization flags.
CFLAGS="$CW_STD_FLAG $CW_MAX_ERRORS_FLAG $CW_DEBUG_FLAGS $CW_WARNING_FLAGS $CW_OPTIMIZE_FLAGS $CW_STRIPPED_CFLAGS"
dnl Put CFLAGS into the Makefile.
AC_SUBST([CFLAGS])
dnl Allow fine tuning if necessary, by substituting the parts too.
AC_SUBST([CW_DEBUG_FLAGS])
AC_SUBST([CW_OPTIMIZE_FLAGS])
AC_SUBST([CW_WARNING_FLAGS])
AC_SUBST([CW_STD_FLAG])
AC_SUBST([CW_MAX_ERRORS_FLAG])
AC_SUBST([CW_STRIPPED_CFLAGS])
AC_SUBST([DOXYGEN_DEBUG])
AC_SUBST([DOXYGEN_CWDEBUG], [])
AC_LANG_POP([C])
])
