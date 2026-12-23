#!/usr/bin/env python3
"""Adds the Apple Watch app (watch-app/) to a Mirror Drop Xcode project, inside the iPhone app.

    python3 tools/add-watch.py path/to/MirrorDrop.xcodeproj [--bundle com.you.mirrordrop]

Works on the project in xcode/ and on one made from Xcode's own iOS App template. Running it again only refreshes the watch's files.
--bundle also sets the iPhone app's bundle ID in the project: the watch app must carry the same one with ".watchkitapp" after it, so don't
override PRODUCT_BUNDLE_IDENTIFIER on xcodebuild's command line once the watch is in (that would give both apps the same ID).
"""
import os, re, shutil, sys

NAME = 'MirrorDropWatch'
FILES = ['WatchApp.swift', 'WatchShow.swift', 'WatchGame.swift', 'Assets.xcassets']


def main():
    args = sys.argv[1:]
    bundle = args.pop(args.index('--bundle') + 1) if '--bundle' in args else None
    args = [a for a in args if a != '--bundle']
    if len(args) != 1 or (bundle is not None and not re.fullmatch(r'[A-Za-z0-9.-]+', bundle)):
        sys.exit(__doc__)
    project = os.path.abspath(args[0])
    path = os.path.join(project, 'project.pbxproj')
    text = original = open(path, encoding='utf-8').read()

    def save():   # the project, and the watch's own files beside the iPhone app's folder
        here = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'watch-app')
        there = os.path.join(os.path.dirname(project), NAME)
        if os.path.isdir(there):
            shutil.rmtree(there)
        shutil.copytree(here, there)
        open(path, 'w', encoding='utf-8').write(text)

    # the iPhone app's target and its build settings
    apps = [m for m in re.finditer(r'^\t\t(\w{24}) /\* ([^*]+) \*/ = \{\n\t\t\tisa = PBXNativeTarget;.*?^\t\t\};\n', text, re.S | re.M)
            if 'product-type.application"' in m[0] and m[2] != NAME]
    if len(apps) != 1:
        sys.exit('I expected one app in this project and found %d: %s' % (len(apps), ', '.join(m[2] for m in apps)))
    app = apps[0][0]
    lists = re.search(r'buildConfigurationList = (\w{24})', app)[1]
    configs = re.findall(r'(\w{24}) /\*', re.search(r'^\t\t%s [^\n]*= \{.*?buildConfigurations = \((.*?)\);' % lists, text, re.S | re.M)[1])
    block = lambda i: re.search(r'^\t\t%s /\*[^\n]*\*/ = \{\n.*?^\t\t\};\n' % i, text, re.S | re.M)[0]
    setting = lambda key: (re.search(r'^\t\t\t\t%s = ("?)(.*?)\1;$' % key, block(configs[0]), re.M) or [None, None, None])[2]
    if bundle:
        for c in configs:
            b = block(c)
            text = text.replace(b, re.sub(r'(PRODUCT_BUNDLE_IDENTIFIER = )[^;]*;', r'\g<1>"%s";' % bundle, b))
    ident = bundle or setting('PRODUCT_BUNDLE_IDENTIFIER')
    if not ident or '$' in ident:
        sys.exit("I couldn't read the iPhone app's bundle ID; pass it with --bundle.")

    if NAME in original:   # already in: only the IDs may have changed
        text = re.sub(r'(PRODUCT_BUNDLE_IDENTIFIER = )"[^"]*\.watchkitapp";', r'\g<1>"%s.watchkitapp";' % ident, text)
        text = re.sub(r'(INFOPLIST_KEY_WKCompanionAppBundleIdentifier = )"[^"]*";', r'\g<1>"%s";' % ident, text)
        save()
        print('The Apple Watch app is up to date (%s.watchkitapp).' % ident)
        return

    n = iter(range(1, 99))
    new = lambda: '4D44AA0000000000000000%02X' % next(n)
    root = re.search(r'rootObject = (\w{24})', text)[1]
    pr = block(root)
    main_group, products = re.search(r'mainGroup = (\w{24})', pr)[1], re.search(r'productRefGroup = (\w{24})', pr)[1]
    product, group, target, sources, frameworks, resources, proxy, depend, embed, embedded, conf = (new() for _ in range(11))
    debug, release = new(), new()
    refs = {f: (new(), new()) for f in FILES}   # file reference, build file

    objects = ['/* Begin Apple Watch app */']
    obj = lambda i, note, body: objects.append('\t\t%s /* %s */ = {\n%s\t\t};' % (i, note, ''.join('\t\t\t%s\n' % l for l in body.strip('\n').split('\n'))))
    for f, (ref, build) in refs.items():
        kind = 'folder.assetcatalog' if f.endswith('.xcassets') else 'sourcecode.swift'
        objects.append('\t\t%s /* %s */ = {isa = PBXFileReference; lastKnownFileType = %s; path = %s; sourceTree = "<group>"; };' % (ref, f, kind, f))
        objects.append('\t\t%s /* %s */ = {isa = PBXBuildFile; fileRef = %s /* %s */; };' % (build, f, ref, f))
    objects.append('\t\t%s /* %s.app */ = {isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = %s.app; sourceTree = BUILT_PRODUCTS_DIR; };' % (product, NAME, NAME))
    objects.append('\t\t%s /* %s.app in Embed Watch Content */ = {isa = PBXBuildFile; fileRef = %s /* %s.app */; settings = {ATTRIBUTES = (RemoveHeadersOnCopy, ); }; };' % (embedded, NAME, product, NAME))
    listed = lambda ids: ''.join('\t%s,\n' % i for i in ids)
    obj(group, NAME, 'isa = PBXGroup;\nchildren = (\n%s);\npath = %s;\nsourceTree = "<group>";' % (listed(r for r, _ in refs.values()), NAME))
    phase = lambda i, note, isa, files: obj(i, note, 'isa = %s;\nbuildActionMask = 2147483647;\nfiles = (\n%s);\nrunOnlyForDeploymentPostprocessing = 0;' % (isa, listed(files)))
    phase(sources, 'Sources', 'PBXSourcesBuildPhase', [b for f, (_, b) in refs.items() if f.endswith('.swift')])
    phase(frameworks, 'Frameworks', 'PBXFrameworksBuildPhase', [])
    phase(resources, 'Resources', 'PBXResourcesBuildPhase', [refs['Assets.xcassets'][1]])
    obj(target, NAME, '''isa = PBXNativeTarget;
buildConfigurationList = %s;
buildPhases = (
\t%s,
\t%s,
\t%s,
);
buildRules = (
);
dependencies = (
);
name = %s;
productName = %s;
productReference = %s;
productType = "com.apple.product-type.application";''' % (conf, sources, frameworks, resources, NAME, NAME, product))
    obj(proxy, 'PBXContainerItemProxy', 'isa = PBXContainerItemProxy;\ncontainerPortal = %s;\nproxyType = 1;\nremoteGlobalIDString = %s;\nremoteInfo = %s;' % (root, target, NAME))
    obj(depend, 'PBXTargetDependency', 'isa = PBXTargetDependency;\ntarget = %s;\ntargetProxy = %s;' % (target, proxy))
    obj(embed, 'Embed Watch Content', 'isa = PBXCopyFilesBuildPhase;\nbuildActionMask = 2147483647;\ndstPath = "$(CONTENTS_FOLDER_PATH)/Watch";\ndstSubfolderSpec = 16;\nfiles = (\n\t%s,\n);\nname = "Embed Watch Content";\nrunOnlyForDeploymentPostprocessing = 0;' % embedded)
    settings = {
        'ASSETCATALOG_COMPILER_APPICON_NAME': 'AppIcon', 'CODE_SIGN_STYLE': 'Automatic', 'GENERATE_INFOPLIST_FILE': 'YES',
        'CURRENT_PROJECT_VERSION': setting('CURRENT_PROJECT_VERSION') or '1', 'MARKETING_VERSION': setting('MARKETING_VERSION') or '1.0',   # Apple wants both apps to carry the same version
        'INFOPLIST_KEY_CFBundleDisplayName': 'Mirror Drop', 'INFOPLIST_KEY_ITSAppUsesNonExemptEncryption': 'NO',
        'INFOPLIST_KEY_UISupportedInterfaceOrientations': 'UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown',
        'INFOPLIST_KEY_WKCompanionAppBundleIdentifier': ident, 'INFOPLIST_KEY_WKRunsIndependentlyOfCompanionApp': 'YES',
        'PRODUCT_BUNDLE_IDENTIFIER': ident + '.watchkitapp', 'PRODUCT_NAME': '$(TARGET_NAME)', 'SDKROOT': 'watchos', 'SKIP_INSTALL': 'YES',
        'SWIFT_VERSION': '5.0', 'TARGETED_DEVICE_FAMILY': '4', 'WATCHOS_DEPLOYMENT_TARGET': '10.0'}
    if setting('DEVELOPMENT_TEAM'):
        settings['DEVELOPMENT_TEAM'] = setting('DEVELOPMENT_TEAM')
    for i, name, more in ((debug, 'Debug', {'SWIFT_ACTIVE_COMPILATION_CONDITIONS': 'DEBUG', 'SWIFT_OPTIMIZATION_LEVEL': '-Onone'}), (release, 'Release', {'SWIFT_OPTIMIZATION_LEVEL': '-O'})):
        obj(i, name, 'isa = XCBuildConfiguration;\nbuildSettings = {\n%s};\nname = %s;' % (''.join('\t%s = "%s";\n' % kv for kv in sorted({**settings, **more}.items())), name))
    obj(conf, 'Build configuration list', 'isa = XCConfigurationList;\nbuildConfigurations = (\n\t%s,\n\t%s,\n);\ndefaultConfigurationIsVisible = 0;\ndefaultConfigurationName = Release;' % (debug, release))
    objects.append('/* End Apple Watch app */\n')

    def put(owner, key, ids):   # adds ids at the end of a list inside an object
        nonlocal text
        b = block(owner)
        changed, count = re.subn(r'(\n\t\t\t%s = \(\n.*?)(\t\t\t\);)' % key, lambda m: m[1] + ''.join('\t\t\t\t%s,\n' % i for i in ids) + m[2], b, count=1, flags=re.S)
        if count != 1:
            sys.exit("This project isn't laid out the way I expected (%s). Nothing was changed in it." % key)
        text = text.replace(b, changed)
    ios = apps[0][1]
    if re.search(r'^\t\t%s /\*' % main_group, text, re.M):
        put(main_group, 'children', [group])
    else:                       # Xcode usually writes the main group without a comment beside its id
        m = re.search(r'^\t\t%s = \{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = \(\n' % main_group, text, re.M)
        if not m:
            sys.exit("I couldn't find the project's main group. Nothing was changed in it.")
        text = text[:m.end()] + '\t\t\t\t%s,\n' % group + text[m.end():]
    put(products, 'children', [product])
    put(root, 'targets', [target])
    put(ios, 'buildPhases', [embed])
    put(ios, 'dependencies', [depend])
    at = re.search(r'^\tobjects = \{\n', text, re.M).end()
    text = text[:at] + '\n' + '\n'.join(objects) + text[at:]
    save()
    print('Added the Apple Watch app (%s.watchkitapp) to %s.' % (ident, os.path.basename(project)))


main()
