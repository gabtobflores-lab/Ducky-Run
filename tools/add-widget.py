#!/usr/bin/env python3
"""Adds the Home Screen widgets (widget-app/) to a Mirror Drop Xcode project, inside the iPhone app.

    python3 tools/add-widget.py path/to/MirrorDrop.xcodeproj [--bundle com.you.mirrordrop]

Works on the project in xcode/, with or without the Apple Watch app (tools/add-watch.py), and on one made from Xcode's own iOS App template.
Running it again only refreshes the widgets' files. --bundle also sets the iPhone app's bundle ID in the project: the widgets carry the same
one with ".widget" after it, so don't override PRODUCT_BUNDLE_IDENTIFIER on xcodebuild's command line (that would give both the same ID).
The game hands the widgets your level and shards through an App Group, "group." and the app's bundle ID: it goes into both entitlements here.
"""
import os, plistlib, re, shutil, sys

NAME = 'MirrorDropWidgets'
SWIFT = ['WidgetApp.swift', 'WidgetViews.swift']
PICTURES = ['BallPink.imageset', 'BallTeal.imageset']   # Quick Play shows the watch app's menu, with the watch app's own balls
GROUPS = 'com.apple.security.application-groups'


def main():
    args = sys.argv[1:]
    bundle = args.pop(args.index('--bundle') + 1) if '--bundle' in args else None
    args = [a for a in args if a != '--bundle']
    if len(args) != 1 or (bundle is not None and not re.fullmatch(r'[A-Za-z0-9.-]+', bundle)):
        sys.exit(__doc__)
    project = os.path.abspath(args[0])
    path, beside = os.path.join(project, 'project.pbxproj'), os.path.dirname(project)
    text = original = open(path, encoding='utf-8').read()

    # the iPhone app's target (the watch app is an application too, for watchos) and its build settings
    block = lambda i: re.search(r'^\t\t%s( /\*[^\n]*\*/)? = \{\n.*?^\t\t\};\n' % i, text, re.S | re.M)[0]
    apps = []
    for m in re.finditer(r'^\t\t(\w{24}) /\* ([^*]+) \*/ = \{\n\t\t\tisa = PBXNativeTarget;.*?^\t\t\};\n', text, re.S | re.M):
        if 'product-type.application"' not in m[0]:
            continue
        ids = re.findall(r'\w{24}', re.search(r'buildConfigurations = \((.*?)\);', block(re.search(r'buildConfigurationList = (\w{24})', m[0])[1]), re.S)[1])
        if 'watchos' not in block(ids[0]):
            apps.append((m, ids))
    if len(apps) != 1:
        sys.exit('I expected one iPhone app in this project and found %d: %s' % (len(apps), ', '.join(m[2] for m, _ in apps)))
    (app, configs) = apps[0]
    setting = lambda key: (re.search(r'^\t\t\t\t%s = ("?)(.*?)\1;$' % key, block(configs[0]), re.M) or [None, None, None])[2]
    if bundle:
        for c in configs:
            b = block(c)
            text = text.replace(b, re.sub(r'(PRODUCT_BUNDLE_IDENTIFIER = )[^;]*;', r'\g<1>"%s";' % bundle, b))
    ident = bundle or setting('PRODUCT_BUNDLE_IDENTIFIER')
    if not ident or '$' in ident:
        sys.exit("I couldn't read the iPhone app's bundle ID; pass it with --bundle.")
    group = 'group.' + ident

    # the App Group in the app's own entitlements (made if the project has none)
    rights = setting('CODE_SIGN_ENTITLEMENTS')
    if not rights:
        rights = app[2] + '.entitlements'
        for c in configs:
            b = block(c)
            text = text.replace(b, b.replace('buildSettings = {\n', 'buildSettings = {\n\t\t\t\tCODE_SIGN_ENTITLEMENTS = "%s";\n' % rights, 1))

    def save():   # the project, the widgets' own files beside the iPhone app's folder, and both entitlements
        here = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
        there = os.path.join(beside, NAME)
        if os.path.isdir(there):
            shutil.rmtree(there)
        shutil.copytree(os.path.join(here, 'widget-app'), there)
        for p in ['Contents.json'] + PICTURES:
            a, b = os.path.join(here, 'watch-app', 'Assets.xcassets', p), os.path.join(there, 'Assets.xcassets', p)
            if os.path.isdir(a):
                shutil.copytree(a, b)
            else:
                os.makedirs(os.path.dirname(b), exist_ok=True)
                shutil.copy(a, b)
        with open(os.path.join(there, 'Widgets.entitlements'), 'wb') as f:
            plistlib.dump({GROUPS: [group]}, f)
        own = os.path.join(beside, rights)
        have = plistlib.load(open(own, 'rb')) if os.path.exists(own) else {}
        have[GROUPS] = [g for g in have.get(GROUPS, []) if not g.endswith('.mirrordrop') or g == group]
        if group not in have[GROUPS]:
            have[GROUPS].append(group)
        with open(own, 'wb') as f:
            plistlib.dump(have, f)
        open(path, 'w', encoding='utf-8').write(text)

    if NAME in original:   # already in: only the ID may have changed
        if '4D44BB000000000000000014' not in original:   # (the pictures' own entry, below)
            sys.exit('This project has an older copy of the widgets, without their pictures. Start again from a fresh copy of xcode/.')
        text = re.sub(r'(PRODUCT_BUNDLE_IDENTIFIER = )"[^"]*\.widget";', r'\g<1>"%s.widget";' % ident, text)
        save()
        print('The Home Screen widgets are up to date (%s.widget).' % ident)
        return

    n = iter(range(1, 99))
    new = lambda: '4D44BB0000000000000000%02X' % next(n)
    root = re.search(r'rootObject = (\w{24})', text)[1]
    pr = block(root)
    main_group, products = re.search(r'mainGroup = (\w{24})', pr)[1], re.search(r'productRefGroup = (\w{24})', pr)[1]
    product, folder, target, sources, frameworks, resources, proxy, depend, embed, embedded, conf, debug, release = (new() for _ in range(13))
    refs = {f: (new(), new()) for f in SWIFT}   # file reference, build file
    plain = {f: new() for f in ('Info.plist', 'Widgets.entitlements', 'Assets.xcassets')}
    drawn = new()   # the pictures' build file

    objects = ['/* Begin Home Screen widgets */']
    obj = lambda i, note, body: objects.append('\t\t%s /* %s */ = {\n%s\t\t};' % (i, note, ''.join('\t\t\t%s\n' % l for l in body.strip('\n').split('\n'))))
    ref = lambda i, f, kind: objects.append('\t\t%s /* %s */ = {isa = PBXFileReference; lastKnownFileType = %s; path = %s; sourceTree = "<group>"; };' % (i, f, kind, f))
    for f, (r, build) in refs.items():
        ref(r, f, 'sourcecode.swift')
        objects.append('\t\t%s /* %s */ = {isa = PBXBuildFile; fileRef = %s /* %s */; };' % (build, f, r, f))
    ref(plain['Info.plist'], 'Info.plist', 'text.plist.xml')
    ref(plain['Widgets.entitlements'], 'Widgets.entitlements', 'text.plist.entitlements')
    ref(plain['Assets.xcassets'], 'Assets.xcassets', 'folder.assetcatalog')
    objects.append('\t\t%s /* Assets.xcassets in Resources */ = {isa = PBXBuildFile; fileRef = %s /* Assets.xcassets */; };' % (drawn, plain['Assets.xcassets']))
    objects.append('\t\t%s /* %s.appex */ = {isa = PBXFileReference; explicitFileType = "wrapper.app-extension"; includeInIndex = 0; path = %s.appex; sourceTree = BUILT_PRODUCTS_DIR; };' % (product, NAME, NAME))
    objects.append('\t\t%s /* %s.appex in Embed Foundation Extensions */ = {isa = PBXBuildFile; fileRef = %s /* %s.appex */; settings = {ATTRIBUTES = (RemoveHeadersOnCopy, ); }; };' % (embedded, NAME, product, NAME))
    listed = lambda ids: ''.join('\t%s,\n' % i for i in ids)
    obj(folder, NAME, 'isa = PBXGroup;\nchildren = (\n%s);\npath = %s;\nsourceTree = "<group>";' % (listed([r for r, _ in refs.values()] + list(plain.values())), NAME))
    phase = lambda i, note, isa, files: obj(i, note, 'isa = %s;\nbuildActionMask = 2147483647;\nfiles = (\n%s);\nrunOnlyForDeploymentPostprocessing = 0;' % (isa, listed(files)))
    phase(sources, 'Sources', 'PBXSourcesBuildPhase', [refs[f][1] for f in SWIFT])
    phase(frameworks, 'Frameworks', 'PBXFrameworksBuildPhase', [])
    phase(resources, 'Resources', 'PBXResourcesBuildPhase', [drawn])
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
productType = "com.apple.product-type.app-extension";''' % (conf, sources, frameworks, resources, NAME, NAME, product))
    obj(proxy, 'PBXContainerItemProxy', 'isa = PBXContainerItemProxy;\ncontainerPortal = %s;\nproxyType = 1;\nremoteGlobalIDString = %s;\nremoteInfo = %s;' % (root, target, NAME))
    obj(depend, 'PBXTargetDependency', 'isa = PBXTargetDependency;\ntarget = %s;\ntargetProxy = %s;' % (target, proxy))
    obj(embed, 'Embed Foundation Extensions', 'isa = PBXCopyFilesBuildPhase;\nbuildActionMask = 2147483647;\ndstPath = "";\ndstSubfolderSpec = 13;\nfiles = (\n\t%s,\n);\nname = "Embed Foundation Extensions";\nrunOnlyForDeploymentPostprocessing = 0;' % embedded)
    settings = {
        'APPLICATION_EXTENSION_API_ONLY': 'YES', 'CODE_SIGN_ENTITLEMENTS': NAME + '/Widgets.entitlements', 'CODE_SIGN_STYLE': 'Automatic',
        'CURRENT_PROJECT_VERSION': setting('CURRENT_PROJECT_VERSION') or '1', 'MARKETING_VERSION': setting('MARKETING_VERSION') or '1.0',   # Apple wants the app and its widgets to carry the same version
        'GENERATE_INFOPLIST_FILE': 'YES', 'INFOPLIST_FILE': NAME + '/Info.plist', 'INFOPLIST_KEY_CFBundleDisplayName': 'Mirror Drop',
        'IPHONEOS_DEPLOYMENT_TARGET': '17.0', 'LD_RUNPATH_SEARCH_PATHS': '$(inherited) @executable_path/Frameworks @executable_path/../../Frameworks',
        'PRODUCT_BUNDLE_IDENTIFIER': ident + '.widget', 'PRODUCT_NAME': '$(TARGET_NAME)', 'SDKROOT': 'iphoneos', 'SKIP_INSTALL': 'YES',
        'SUPPORTED_PLATFORMS': 'iphoneos iphonesimulator', 'SUPPORTS_MACCATALYST': 'NO', 'SWIFT_VERSION': '5.0', 'TARGETED_DEVICE_FAMILY': '1,2'}
    if setting('DEVELOPMENT_TEAM'):
        settings['DEVELOPMENT_TEAM'] = setting('DEVELOPMENT_TEAM')
    for i, name, more in ((debug, 'Debug', {'SWIFT_ACTIVE_COMPILATION_CONDITIONS': 'DEBUG', 'SWIFT_OPTIMIZATION_LEVEL': '-Onone'}), (release, 'Release', {'SWIFT_OPTIMIZATION_LEVEL': '-O'})):
        obj(i, name, 'isa = XCBuildConfiguration;\nbuildSettings = {\n%s};\nname = %s;' % (''.join('\t%s = "%s";\n' % kv for kv in sorted({**settings, **more}.items())), name))
    obj(conf, 'Build configuration list', 'isa = XCConfigurationList;\nbuildConfigurations = (\n\t%s,\n\t%s,\n);\ndefaultConfigurationIsVisible = 0;\ndefaultConfigurationName = Release;' % (debug, release))
    objects.append('/* End Home Screen widgets */\n')

    def put(owner, key, ids):   # adds ids at the end of a list inside an object
        nonlocal text
        b = block(owner)
        changed, count = re.subn(r'(\n\t\t\t%s = \(\n.*?)(\t\t\t\);)' % key, lambda m: m[1] + ''.join('\t\t\t\t%s,\n' % i for i in ids) + m[2], b, count=1, flags=re.S)
        if count != 1:
            sys.exit("This project isn't laid out the way I expected (%s). Nothing was changed in it." % key)
        text = text.replace(b, changed)
    put(main_group, 'children', [folder])
    put(products, 'children', [product])
    put(root, 'targets', [target])
    put(app[1], 'buildPhases', [embed])
    put(app[1], 'dependencies', [depend])
    at = re.search(r'^\tobjects = \{\n', text, re.M).end()
    text = text[:at] + '\n' + '\n'.join(objects) + text[at:]
    save()
    print('Added the Home Screen widgets (%s.widget, %s) to %s.' % (ident, group, os.path.basename(project)))


main()
