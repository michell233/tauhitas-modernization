####### Compiler, tools and options
####### Compiler, tools and options
CC              = C:/mingw32/bin/gcc.exe
CXX             = C:/mingw32/bin/g++.exe
WINDRES         = C:/mingw32/bin/windres.exe
MKDIR           = mkdir
RM              = rm -f
CP              = cp -p

32BIT           = true

JAVADIR         = C:/Users/eluft/Documents/DESTATIS/bellsoft-jdk21.0.11+11-windows-i586/jdk-21.0.11
JAVAINC         = -I"$(JAVADIR)/include" -I"$(JAVADIR)/include/win32"

ifeq ($(32BIT), false)
    BITS        = -m64 -D_LP64
    ARCH        = x86_64
    CND_PLATFORM= MinGW-Windows64
else
    BITS        = -m32
    ARCH        = x86
    CND_PLATFORM= MinGW-Windows
endif

CND_CONF        = Debug
CND_DISTDIR     = dist
CND_BUILDDIR    = build
LIBNAME         = TauHitas

# Pfad zu den frisch gebauten CSP-Bibliotheken
CSPDIR          = ../CSPlibraries/$(CND_DISTDIR)/$(CND_CONF)/$(CND_PLATFORM)
CSPLIBS         = -L$(CSPDIR)

# Solvers Setup
SOLVER = CP,XP,SC
comma:=,
space:= $(null) #
USEDSOLVERS = $(subst $(comma), $(space), $(SOLVER))

# CPLEX 7.5
ifeq ($(32BIT),false)
    CPXDIR      = ../Solvers/Cplex/Cplex125/Windows/64bits
    CPXLIBS     = -L$(CPXDIR) -lcplex125
else
    CPXDIR      = ../Solvers/Cplex/Cplex75
    CPXLIBS     = -L$(CPXDIR)/lib -lcplex75
endif
CPXINC          = -I$(CPXDIR)/include/ilcplex

# XPRESS
XPRDIR          = ../Solvers/XPress
XPRINC          = -I$(XPRDIR)
XPRLIBS         = -L$(XPRDIR) -lxprl -lxprs

# SCIP
DIRLPS          = ../Solvers/scip-3.1.1
DIRSOPLEX       = ../Solvers/soplex-2.0.1
SCIPINC         = -I$(DIRLPS)/src -I$(DIRSOPLEX)/src
SOPLEXLIB       = soplex-2.0.1.mingw.$(ARCH).gnu.opt
NLPILIB         = nlpi.cppad-3.1.1.mingw.$(ARCH).gnu.opt
SCIPLIB         = scip-3.1.1.mingw.$(ARCH).gnu.opt
OBJSCIPLIB      = objscip-3.1.1.mingw.$(ARCH).gnu.opt
LPISPXLIB       = lpispx-3.1.1.mingw.$(ARCH).gnu.opt
SCIPLIBS        = -L$(DIRLPS)/lib -L$(DIRSOPLEX)/lib -l$(OBJSCIPLIB) -l$(SCIPLIB) -l$(NLPILIB) -l$(LPISPXLIB) -l$(SOPLEXLIB)

ifneq (,$(findstring CP,$(USEDSOLVERS)))
	CSPLIBS += -l:CSPlibCPLEX.dll
	SOLVERSINC += $(CPXINC)
	SOLVERSLIBS += $(CPXLIBS)
	ADDCXX += -DLPCP -DBUILD_CPXSTATIC
endif
ifneq (,$(findstring XP,$(USEDSOLVERS)))
	CSPLIBS += -l:CSPlibXPRESS.dll
	SOLVERSINC += $(XPRINC)
	SOLVERSLIBS += $(XPRLIBS)
	ADDCXX += -DLPXP
endif
ifneq (,$(findstring SC,$(USEDSOLVERS)))
	CSPLIBS += -l:CSPlibSCIP.dll
	SOLVERSINC += $(SCIPINC)
	SOLVERSLIBS += $(SCIPLIBS)
	ADDCXX += -DLPSC
endif

# Dynamische Source-Erkennung (Kompiliert automatisch alle .cpp-Dateien im src-Ordner)
OBJECTDIR       = $(CND_BUILDDIR)/$(CND_CONF)/$(CND_PLATFORM)
SOURCES         = $(wildcard src/*.cpp)
OBJECTS         = $(patsubst src/%.cpp, $(OBJECTDIR)/src/%.o, $(SOURCES))
VERSIONOBJ      = $(OBJECTDIR)/src/Versioninfo.o

LDLIBSOPTIONS   = $(CSPLIBS) $(SOLVERSLIBS) $(VERSIONOBJ)
CXXFLAGS        = -g -O2 -DSECBOUNDS $(BITS) $(ADDCXX) -fPIC -std=c++11 -fpermissive -Wall -fno-strict-aliasing
LDFLAGS         = $(CXXFLAGS) -Wl,--subsystem,windows -Wl,--kill-at -shared 

.PHONY: all clean

all: setup $(VERSIONOBJ) $(OBJECTS)
	$(CXX) $(LDFLAGS) -o $(CND_DISTDIR)/$(CND_CONF)/$(CND_PLATFORM)/libtauhitas.dll $(OBJECTS) $(LDLIBSOPTIONS)
	$(CP) $(CND_DISTDIR)/$(CND_CONF)/$(CND_PLATFORM)/libtauhitas.dll ../tauargus-modernization/dlls/$(LIBNAME).dll

setup:
	$(MKDIR) -p $(OBJECTDIR)/src
	$(MKDIR) -p $(CND_DISTDIR)/$(CND_CONF)/$(CND_PLATFORM)
	$(MKDIR) -p ../tauargus

$(VERSIONOBJ): ./src/Versioninfo.rc
	$(WINDRES) $< $@

$(OBJECTDIR)/src/%.o: src/%.cpp
	$(CXX) -c $(CXXFLAGS) $(SOLVERSINC) $(JAVAINC) -o $@ $<

clean:
	$(RM) -r $(CND_BUILDDIR)/$(CND_CONF)
	$(RM) $(CND_DISTDIR)/$(CND_CONF)/$(CND_PLATFORM)/*.dll