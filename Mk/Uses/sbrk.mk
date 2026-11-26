# handle ports requring sbrk
#
# Feature:		sbrk
# Usage:		USES=sbrk
# Valid ARGS:		lib
# ARGS description:
# broken		Users sbrk and can't be fixed with libsbrk.  If
#			defined, BROKEN_sbrk describes the reason.
# lib			Link with libsbrk on OS versions that require it
#			(subject to the port supporting LDFLAGS).
#			Add -D_WANT_SBRK so sbrk() is declared iN unistd.h.
#
# Where sbrk is entierly unavailable (aarch64, loongarch, and riscv64)
# or requires extra effort to link (FreeBSD 16), handle that case.  With
# no argument or where there is no workaround, mark ports broken.
#
# WARNING: sbrk using ports will be DEPRECATED in the future.
#
# MAINTAINER:	brooks@FreeBSD.org

.if !defined(_INCLUDE_USES_SBRK_MK)
_INCLUDE_USES_SBRK_MK=	yes

_NOBRK_VERSION=	1600032
_BRK_ARCHES=	amd64 arm i386 powerpc

_valid_ARGS=	broken lib

.  for arg in ${sbrk_ARGS}
.    if empty(_valid_ARGS:M${arg})
IGNORE=	Incorrect 'USES+=sbrk:${sbrk_ARGS:ts,}' usage: argument [${arg}] is not recognized
.    endif
.  endfor

.  if !${_BRK_ARCHES:M${ARCH}}
BROKEN=	requires sbrk (not available on ${ARCH})
.  elif ${OSVERSION} >= ${_NOBRK_VERSION}
.    if empty(sbrk_ARGS)
BROKEN?=	requires sbrk (no longer available)
.    endif
.    if ${sbrk_ARGS:Mbroken}
BROKEN?=	${BROKEN_sbrk:Urequires sbrk (no longer available)}
.    endif
.    if ${sbrk_ARGS:Mlib}
LIB_DEPENDS+=	libsbrk.so:devel/libsbrk
CFLAGS+=	-D_WANT_SBRK
LDFLAGS+=	-lsbrk
.    endif
.  endif
.endif
