PORTNAME=	anisette-v3-server
DISTVERSION=	0.0.1.20261126
CATEGORIES=	sysutils
MASTER_SITES=	https://github.com/Dadoum/anisette-v3-server/archive/
DISTFILES=	${GH_COMMIT}${EXTRACT_SUFX}
DISTNAME=	anisette-v3-server-${GH_COMMIT}
EXTRACT_SUFX=	.tar.gz
WRKSRC=		${WRKDIR}/${DISTNAME}

MAINTAINER=	root@localhost
COMMENT=	Anisette v3 server for SideStore, LiveContainer and AltServer
WWW=		https://github.com/Dadoum/anisette-v3-server

LICENSE=	LGPL21

GH_COMMIT=	e270640b965b4dfb98270995aca6ce9fced47410
PROVISION_COMMIT=	7717ce1f7b3c9779fe9982005d07b6665071a239

USES=		localbase
ALLOW_NETWORKING=	yes

BUILD_DEPENDS=	${LOCALBASE}/bin/ldc2:lang/ldc \
		${LOCALBASE}/bin/dub:devel/dub \
		${LOCALBASE}/bin/git:devel/git
LIB_DEPENDS=	libcurl.so:ftp/curl

USERS=		_anisette
GROUPS=		_anisette
PLIST_FILES=	sbin/anisette-v3-server

do-build:
	@/usr/bin/rm -rf ${WRKSRC}/provision
	@${LOCALBASE}/bin/git init -q ${WRKSRC}/provision
	@${LOCALBASE}/bin/git -C ${WRKSRC}/provision remote add origin https://github.com/Dadoum/Provision.git
	@${LOCALBASE}/bin/git -C ${WRKSRC}/provision fetch -q --depth 1 origin ${PROVISION_COMMIT}
	@${LOCALBASE}/bin/git -C ${WRKSRC}/provision checkout -q FETCH_HEAD
	@/bin/cp ${FILESDIR}/freebsd.d ${WRKSRC}/provision/lib/provision/compat/freebsd.d
	@/usr/bin/patch -d ${WRKSRC}/provision -p1 < ${FILESDIR}/patch-provision-symbols.d
	@/usr/bin/patch -d ${WRKSRC}/provision -p1 < ${FILESDIR}/patch-provision-androidlibrary.d
	@/bin/cp ${FILESDIR}/dub.json ${WRKSRC}/dub.json
	@/bin/cp ${FILESDIR}/dub.selections.json ${WRKSRC}/dub.selections.json
	@cd ${WRKSRC} && ${SETENV} HOME=${WRKDIR} PATH=${LOCALBASE}/bin:$$PATH \
		${LOCALBASE}/bin/dub build --compiler=${LOCALBASE}/bin/ldc2 \
		-c static --build-mode allAtOnce -b release

do-install:
	${INSTALL_PROGRAM} ${WRKSRC}/anisette-v3-server ${STAGEDIR}${PREFIX}/sbin/anisette-v3-server

.include <bsd.port.mk>
