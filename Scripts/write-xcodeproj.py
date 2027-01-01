#!/usr/bin/env python3
"""Emit YardCast.xcodeproj for the app + widget (+ local YardCastCore package)."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJ = ROOT / "YardCast.xcodeproj" / "project.pbxproj"
PROJ.parent.mkdir(parents=True, exist_ok=True)

# Stable IDs for reproducible project file
IDS = {
    "project": "YC0000000000000000000001",
    "mainGroup": "YC0000000000000000000002",
    "products": "YC0000000000000000000003",
    "appTarget": "YC0000000000000000000010",
    "widgetTarget": "YC0000000000000000000011",
    "appProduct": "YC0000000000000000000020",
    "widgetProduct": "YC0000000000000000000021",
    "appSources": "YC0000000000000000000030",
    "widgetSources": "YC0000000000000000000031",
    "frameworksApp": "YC0000000000000000000032",
    "frameworksWidget": "YC0000000000000000000033",
    "embedPhases": "YC0000000000000000000034",
    "localPkg": "YC0000000000000000000040",
    "coreDepApp": "YC0000000000000000000041",
    "coreDepWidget": "YC0000000000000000000042",
    "projectConfigList": "YC0000000000000000000050",
    "appConfigList": "YC0000000000000000000051",
    "widgetConfigList": "YC0000000000000000000052",
    "projectDebug": "YC0000000000000000000060",
    "projectRelease": "YC0000000000000000000061",
    "appDebug": "YC0000000000000000000062",
    "appRelease": "YC0000000000000000000063",
    "widgetDebug": "YC0000000000000000000064",
    "widgetRelease": "YC0000000000000000000065",
}

VERSION = "0.2.11"


def discover_app_swift() -> list[str]:
    yardcast = ROOT / "YardCast"
    paths = sorted(yardcast.rglob("*.swift"))
    return [str(p.relative_to(ROOT)).replace("\\", "/") for p in paths]


APP_SWIFT = discover_app_swift()
WIDGET_SWIFT = [
    "YardCastWidget/YardCastWidget.swift",
    "YardCastWidget/YardCastWidgetBundle.swift",
]


def fid(path: str) -> str:
    return f"YC{hash(path) & 0xFFFFFFFFFFFFFFFF:016X}"


app_files = {p: fid(p) for p in APP_SWIFT}
widget_files = {p: fid(p) for p in WIDGET_SWIFT}

# Warnings-as-errors apply only to app/widget targets — not project-level (Xcode passes
# -suppress-warnings for SPM dependencies, which conflicts with -warnings-as-errors).
target_strict_swift = (
    "GCC_TREAT_WARNINGS_AS_ERRORS = YES; SWIFT_STRICT_CONCURRENCY = complete; "
    "SWIFT_TREAT_WARNINGS_AS_ERRORS = YES; SWIFT_VERSION = 6.0;"
)
shared_build = (
    "CLANG_ENABLE_OBJC_ARC = YES; CLANG_WARN_DOCUMENTATION_COMMENTS = YES; COPY_PHASE_STRIP = NO; "
    "DEBUG_INFORMATION_FORMAT = dwarf; ENABLE_STRICT_OBJC_MSGSEND = YES; GCC_NO_COMMON_BLOCKS = YES; "
    "GCC_WARN_64_TO_32_BIT_CONVERSION = YES; "
    "MACOSX_DEPLOYMENT_TARGET = 26.0; ONLY_ACTIVE_ARCH = YES; SDKROOT = macosx; "
    "SWIFT_STRICT_CONCURRENCY = complete; SWIFT_VERSION = 6.0;"
)

proj = f'''// !$*UTF8*$!
{{
	archiveVersion = 1;
	classes = {{
	}};
	objectVersion = 60;
	objects = {{

/* Begin PBXBuildFile section */
'''
for path, i in app_files.items():
    name = Path(path).name
    proj += f"\t\t{i} /* {name} in Sources */ = {{isa = PBXBuildFile; fileRef = {i}R /* {name} */; }};\n"
for path, i in widget_files.items():
    name = Path(path).name
    proj += f"\t\t{i} /* {name} in Sources */ = {{isa = PBXBuildFile; fileRef = {i}R /* {name} */; }};\n"
proj += f"\t\t{IDS['widgetProduct']}E /* YardCastWidget.appex in Embed App Extensions */ = {{isa = PBXBuildFile; fileRef = {IDS['widgetProduct']} /* YardCastWidget.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};\n"
proj += f"\t\t{IDS['coreDepApp']} /* YardCastCore in Frameworks */ = {{isa = PBXBuildFile; productRef = {IDS['coreDepApp']}P /* YardCastCore */; }};\n"
proj += f"\t\t{IDS['coreDepWidget']} /* YardCastCore in Frameworks */ = {{isa = PBXBuildFile; productRef = {IDS['coreDepWidget']}P /* YardCastCore */; }};\n"

proj += "/* End PBXBuildFile section */\n\n/* Begin PBXContainerItemProxy section */\n"
proj += f"\t\t{IDS['embedPhases']}P /* PBXContainerItemProxy */ = {{isa = PBXContainerItemProxy; containerPortal = {IDS['project']} /* Project object */; proxyType = 1; remoteGlobalIDString = {IDS['widgetTarget']}; remoteInfo = YardCastWidget; }};\n"
proj += "/* End PBXContainerItemProxy section */\n\n/* Begin PBXCopyFilesBuildPhase section */\n"
proj += f"\t\t{IDS['embedPhases']} /* Embed Foundation Extensions */ = {{isa = PBXCopyFilesBuildPhase; buildActionMask = 2147483647; dstPath = \"\"; dstSubfolderSpec = 13; files = ({IDS['widgetProduct']}E /* YardCastWidget.appex in Embed App Extensions */, ); name = \"Embed Foundation Extensions\"; runOnlyForDeploymentPostprocessing = 0; }};\n"
proj += "/* End PBXCopyFilesBuildPhase section */\n\n/* Begin PBXFileReference section */\n"
proj += f"\t\t{IDS['appProduct']} /* YardCast.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = YardCast.app; sourceTree = BUILT_PRODUCTS_DIR; }};\n"
proj += f"\t\t{IDS['widgetProduct']} /* YardCastWidget.appex */ = {{isa = PBXFileReference; explicitFileType = \"wrapper.app-extension\"; includeInIndex = 0; path = YardCastWidget.appex; sourceTree = BUILT_PRODUCTS_DIR; }};\n"
for path, i in app_files.items():
    name = Path(path).name
    rel = Path(path).relative_to("YardCast").as_posix()
    path_attr = rel if rel != name else name
    proj += f"\t\t{i}R /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {path_attr}; sourceTree = \"<group>\"; }};\n"
for path, i in widget_files.items():
    name = Path(path).name
    proj += f"\t\t{i}R /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {name}; sourceTree = \"<group>\"; }};\n"
proj += "\t\tYCASSETS /* Assets.xcassets */ = {isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; sourceTree = \"<group>\"; };\n"
proj += "\t\tYCAPPPLIST /* Info.plist */ = {isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = \"<group>\"; };\n"
proj += "\t\tYCENTITLEMENTS /* YardCast.entitlements */ = {isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = YardCast.entitlements; sourceTree = \"<group>\"; };\n"
proj += "\t\tYCWIDGETPLIST /* Info.plist */ = {isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = \"<group>\"; };\n"
proj += "/* End PBXFileReference section */\n\n/* Begin PBXFrameworksBuildPhase section */\n"
proj += f"\t\t{IDS['frameworksApp']} /* Frameworks */ = {{isa = PBXFrameworksBuildPhase; buildActionMask = 2147483647; files = ({IDS['coreDepApp']} /* YardCastCore in Frameworks */, ); runOnlyForDeploymentPostprocessing = 0; }};\n"
proj += f"\t\t{IDS['frameworksWidget']} /* Frameworks */ = {{isa = PBXFrameworksBuildPhase; buildActionMask = 2147483647; files = ({IDS['coreDepWidget']} /* YardCastCore in Frameworks */, ); runOnlyForDeploymentPostprocessing = 0; }};\n"
proj += "/* End PBXFrameworksBuildPhase section */\n\n/* Begin PBXGroup section */\n"
proj += f"\t\t{IDS['mainGroup']} = {{isa = PBXGroup; children = (YARDG, YCWIDGETG, YCPACKAGES, {IDS['products']} /* Products */, ); sourceTree = \"<group>\"; }};\n"
proj += f"\t\t{IDS['products']} /* Products */ = {{isa = PBXGroup; children = ({IDS['appProduct']} /* YardCast.app */, {IDS['widgetProduct']} /* YardCastWidget.appex */, ); name = Products; sourceTree = \"<group>\"; }};\n"
proj += f"\t\tYARDG /* YardCast */ = {{isa = PBXGroup; children = ({''.join(f'{i}R /* {Path(p).name} */,' for p, i in app_files.items())} YCASSETS /* Assets.xcassets */, YCAPPPLIST /* Info.plist */, YCENTITLEMENTS /* YardCast.entitlements */, ); path = YardCast; sourceTree = \"<group>\"; }};\n"
proj += f"\t\tYCWIDGETG /* YardCastWidget */ = {{isa = PBXGroup; children = ({''.join(f'{i}R /* {Path(p).name} */,' for p, i in widget_files.items())} YCWIDGETPLIST /* Info.plist */, ); path = YardCastWidget; sourceTree = \"<group>\"; }};\n"
proj += "\t\tYCPACKAGES /* Packages */ = {isa = PBXGroup; children = (YCCOREPKG /* YardCastCore */, ); name = Packages; sourceTree = \"<group>\"; };\n"
proj += "\t\tYCCOREPKG /* YardCastCore */ = {isa = PBXGroup; children = (); name = YardCastCore; path = Packages/YardCastCore; sourceTree = \"<group>\"; };\n"
proj += "/* End PBXGroup section */\n\n/* Begin PBXNativeTarget section */\n"
proj += f"\t\t{IDS['appTarget']} /* YardCast */ = {{isa = PBXNativeTarget; buildConfigurationList = {IDS['appConfigList']} /* Build configuration list for PBXNativeTarget \"YardCast\" */; buildPhases = ({IDS['appSources']} /* Sources */, {IDS['frameworksApp']} /* Frameworks */, YCRESOURCES /* Resources */, {IDS['embedPhases']} /* Embed Foundation Extensions */, ); buildRules = (); dependencies = (YCWIDGETDEP /* PBXTargetDependency */, ); name = YardCast; packageProductDependencies = ({IDS['coreDepApp']}P /* YardCastCore */, ); productName = YardCast; productReference = {IDS['appProduct']} /* YardCast.app */; productType = \"com.apple.product-type.application\"; }};\n"
proj += f"\t\t{IDS['widgetTarget']} /* YardCastWidget */ = {{isa = PBXNativeTarget; buildConfigurationList = {IDS['widgetConfigList']} /* Build configuration list for PBXNativeTarget \"YardCastWidget\" */; buildPhases = ({IDS['widgetSources']} /* Sources */, {IDS['frameworksWidget']} /* Frameworks */, ); buildRules = (); dependencies = (); name = YardCastWidget; packageProductDependencies = ({IDS['coreDepWidget']}P /* YardCastCore */, ); productName = YardCastWidget; productReference = {IDS['widgetProduct']} /* YardCastWidget.appex */; productType = \"com.apple.product-type.app-extension\"; }};\n"
proj += "/* End PBXNativeTarget section */\n\n/* Begin PBXProject section */\n"
proj += f"\t\t{IDS['project']} /* Project object */ = {{isa = PBXProject; attributes = {{BuildIndependentTargetsInParallel = 1; LastSwiftUpdateCheck = 2600; LastUpgradeCheck = 2600; TargetAttributes = {{{IDS['appTarget']} = {{CreatedOnToolsVersion = 26.0; }}; {IDS['widgetTarget']} = {{CreatedOnToolsVersion = 26.0; }}; }}; }}; buildConfigurationList = {IDS['projectConfigList']} /* Build configuration list for PBXProject \"YardCast\" */; compatibilityVersion = \"Xcode 15.0\"; developmentRegion = en; hasScannedForEncodings = 0; knownRegions = (en, Base, ); mainGroup = {IDS['mainGroup']}; packageReferences = ({IDS['localPkg']} /* XCLocalSwiftPackageReference \"YardCastCore\" */, ); productRefGroup = {IDS['products']} /* Products */; projectDirPath = \"\"; projectRoot = \"\"; targets = ({IDS['appTarget']} /* YardCast */, {IDS['widgetTarget']} /* YardCastWidget */, ); }};\n"
proj += "/* End PBXProject section */\n\n/* Begin PBXResourcesBuildPhase section */\n"
proj += "\t\tYCRESOURCES /* Resources */ = {isa = PBXResourcesBuildPhase; buildActionMask = 2147483647; files = (YCASSETBUILD /* Assets.xcassets in Resources */, ); runOnlyForDeploymentPostprocessing = 0; };\n"
proj += "/* End PBXResourcesBuildPhase section */\n\n/* Begin PBXSourcesBuildPhase section */\n"
proj += f"\t\t{IDS['appSources']} /* Sources */ = {{isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = ({', '.join(f'{i} /* {Path(p).name} in Sources */' for p, i in app_files.items())}, ); runOnlyForDeploymentPostprocessing = 0; }};\n"
proj += f"\t\t{IDS['widgetSources']} /* Sources */ = {{isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = ({', '.join(f'{i} /* {Path(p).name} in Sources */' for p, i in widget_files.items())}, ); runOnlyForDeploymentPostprocessing = 0; }};\n"
proj += "/* End PBXSourcesBuildPhase section */\n\n/* Begin PBXTargetDependency section */\n"
proj += f"\t\tYCWIDGETDEP /* PBXTargetDependency */ = {{isa = PBXTargetDependency; target = {IDS['widgetTarget']} /* YardCastWidget */; targetProxy = {IDS['embedPhases']}P /* PBXContainerItemProxy */; }};\n"
proj += "/* End PBXTargetDependency section */\n\n/* Begin XCBuildConfiguration section */\n"
proj += f"\t\t{IDS['projectDebug']} /* Debug */ = {{isa = XCBuildConfiguration; buildSettings = {{ALWAYS_SEARCH_USER_PATHS = NO; ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES; CLANG_ANALYZER_NONNULL = YES; CLANG_CXX_LANGUAGE_STANDARD = \"gnu++20\"; CLANG_ENABLE_MODULES = YES; {shared_build} MTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE; SWIFT_ACTIVE_COMPILATION_CONDITIONS = \"DEBUG $(inherited)\"; }}; name = Debug; }};\n"
proj += f"\t\t{IDS['projectRelease']} /* Release */ = {{isa = XCBuildConfiguration; buildSettings = {{ALWAYS_SEARCH_USER_PATHS = NO; ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES; CLANG_ANALYZER_NONNULL = YES; CLANG_CXX_LANGUAGE_STANDARD = \"gnu++20\"; CLANG_ENABLE_MODULES = YES; {shared_build} MTL_ENABLE_DEBUG_INFO = NO; SWIFT_COMPILATION_MODE = wholemodule; }}; name = Release; }};\n"
app_sign = (
    f"CODE_SIGN_ENTITLEMENTS = YardCast/YardCast.entitlements; ENABLE_APP_SANDBOX = YES;"
)
proj += f"\t\t{IDS['appDebug']} /* Debug */ = {{isa = XCBuildConfiguration; buildSettings = {{ARCHS = arm64; ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon; CODE_SIGN_STYLE = Automatic; CURRENT_PROJECT_VERSION = {VERSION}; DEVELOPMENT_TEAM = \"\"; ENABLE_HARDENED_RUNTIME = YES; GENERATE_INFOPLIST_FILE = NO; INFOPLIST_FILE = YardCast/Info.plist; INFOPLIST_KEY_CFBundleDisplayName = YardCast; LD_RUNPATH_SEARCH_PATHS = (\"$(inherited)\", \"@executable_path/../Frameworks\", ); MARKETING_VERSION = {VERSION}; PRODUCT_BUNDLE_IDENTIFIER = co.dataspike.yardcast; PRODUCT_NAME = \"$(TARGET_NAME)\"; {app_sign} {target_strict_swift} SWIFT_EMIT_LOC_STRINGS = YES; }}; name = Debug; }};\n"
proj += f"\t\t{IDS['appRelease']} /* Release */ = {{isa = XCBuildConfiguration; buildSettings = {{ARCHS = arm64; ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon; CODE_SIGN_STYLE = Automatic; CURRENT_PROJECT_VERSION = {VERSION}; DEVELOPMENT_TEAM = \"\"; ENABLE_HARDENED_RUNTIME = YES; GENERATE_INFOPLIST_FILE = NO; INFOPLIST_FILE = YardCast/Info.plist; INFOPLIST_KEY_CFBundleDisplayName = YardCast; LD_RUNPATH_SEARCH_PATHS = (\"$(inherited)\", \"@executable_path/../Frameworks\", ); MARKETING_VERSION = {VERSION}; PRODUCT_BUNDLE_IDENTIFIER = co.dataspike.yardcast; PRODUCT_NAME = \"$(TARGET_NAME)\"; {app_sign} {target_strict_swift} SWIFT_EMIT_LOC_STRINGS = YES; }}; name = Release; }};\n"
proj += f"\t\t{IDS['widgetDebug']} /* Debug */ = {{isa = XCBuildConfiguration; buildSettings = {{ARCHS = arm64; CODE_SIGN_STYLE = Automatic; CURRENT_PROJECT_VERSION = {VERSION}; GENERATE_INFOPLIST_FILE = NO; INFOPLIST_FILE = YardCastWidget/Info.plist; LD_RUNPATH_SEARCH_PATHS = (\"$(inherited)\", \"@executable_path/../Frameworks\", \"@executable_path/../../../../Frameworks\", ); MARKETING_VERSION = {VERSION}; PRODUCT_BUNDLE_IDENTIFIER = co.dataspike.yardcast.widget; PRODUCT_NAME = \"$(TARGET_NAME)\"; {target_strict_swift} SKIP_INSTALL = YES; SWIFT_EMIT_LOC_STRINGS = YES; }}; name = Debug; }};\n"
proj += f"\t\t{IDS['widgetRelease']} /* Release */ = {{isa = XCBuildConfiguration; buildSettings = {{ARCHS = arm64; CODE_SIGN_STYLE = Automatic; CURRENT_PROJECT_VERSION = {VERSION}; GENERATE_INFOPLIST_FILE = NO; INFOPLIST_FILE = YardCastWidget/Info.plist; LD_RUNPATH_SEARCH_PATHS = (\"$(inherited)\", \"@executable_path/../Frameworks\", \"@executable_path/../../../../Frameworks\", ); MARKETING_VERSION = {VERSION}; PRODUCT_BUNDLE_IDENTIFIER = co.dataspike.yardcast.widget; PRODUCT_NAME = \"$(TARGET_NAME)\"; {target_strict_swift} SKIP_INSTALL = YES; SWIFT_EMIT_LOC_STRINGS = YES; }}; name = Release; }};\n"
proj += "/* End XCBuildConfiguration section */\n\n/* Begin XCConfigurationList section */\n"
proj += f"\t\t{IDS['projectConfigList']} /* Build configuration list for PBXProject \"YardCast\" */ = {{isa = XCConfigurationList; buildConfigurations = ({IDS['projectDebug']} /* Debug */, {IDS['projectRelease']} /* Release */, ); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release; }};\n"
proj += f"\t\t{IDS['appConfigList']} /* Build configuration list for PBXNativeTarget \"YardCast\" */ = {{isa = XCConfigurationList; buildConfigurations = ({IDS['appDebug']} /* Debug */, {IDS['appRelease']} /* Release */, ); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release; }};\n"
proj += f"\t\t{IDS['widgetConfigList']} /* Build configuration list for PBXNativeTarget \"YardCastWidget\" */ = {{isa = XCConfigurationList; buildConfigurations = ({IDS['widgetDebug']} /* Debug */, {IDS['widgetRelease']} /* Release */, ); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release; }};\n"
proj += "/* End XCConfigurationList section */\n\n/* Begin XCLocalSwiftPackageReference section */\n"
proj += f"\t\t{IDS['localPkg']} /* XCLocalSwiftPackageReference \"YardCastCore\" */ = {{isa = XCLocalSwiftPackageReference; relativePath = Packages/YardCastCore; }};\n"
proj += "/* End XCLocalSwiftPackageReference section */\n\n/* Begin XCSwiftPackageProductDependency section */\n"
proj += f"\t\t{IDS['coreDepApp']}P /* YardCastCore */ = {{isa = XCSwiftPackageProductDependency; productName = YardCastCore; }};\n"
proj += f"\t\t{IDS['coreDepWidget']}P /* YardCastCore */ = {{isa = XCSwiftPackageProductDependency; productName = YardCastCore; }};\n"
proj += "/* End XCSwiftPackageProductDependency section */\n"
proj += "\t};\n\trootObject = " + IDS["project"] + " /* Project object */;\n}\n"

# Missing build file entries for assets - append manually
asset_build = "\t\tYCASSETBUILD /* Assets.xcassets in Resources */ = {isa = PBXBuildFile; fileRef = YCASSETS /* Assets.xcassets */; };\n"
proj = proj.replace("/* End PBXBuildFile section */", asset_build + "/* End PBXBuildFile section */")

PROJ.write_text(proj)
print(f"Wrote {PROJ}")