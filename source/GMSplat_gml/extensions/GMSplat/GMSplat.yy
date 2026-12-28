{
  "$GMExtension": "",
  "%Name": "GMSplat",
  "androidactivityinject": null,
  "androidclassname": "GMSplat",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMSplat",
  "copyToTargets": -1,
  "description": "Gaussian splats: real places scanned with a camera, drawn in GameMaker. Reads .ply, .splat and .spz",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMSplat.ext",
      "final": "splat_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__splat_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__splat_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_get_cloud_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_get_cloud_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_get_cloud_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_cloud_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} cloud\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_cloud_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_cloud_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} cloud\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_cloud_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_cloud_copy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} cloud\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_copy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_cloud_copy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__splat_cloud_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} cloud\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__splat_cloud_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_cloud_get_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} cloud\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_get_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_cloud_get_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__splat_cloud_transform",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_transform",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__splat_cloud_transform",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_cloud_crop_box",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} cloud\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} inside\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_crop_box",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_cloud_crop_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_cloud_crop_ball",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} cloud\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} radius\n@param {Real} inside\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_crop_ball",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_cloud_crop_ball",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_cloud_remove_faint",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} cloud\n@param {Real} alpha\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_remove_faint",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_cloud_remove_faint",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_cloud_reduce",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} cloud\n@param {Real} count\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_reduce",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_cloud_reduce",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "splat_cloud_append",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} cloud\n@param {Real} second\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_append",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "splat_cloud_append",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__splat_cloud_raycast",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__splat_cloud_raycast",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__splat_cloud_raycast",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____splat_cloud_load",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____splat_cloud_load",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____splat_cloud_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____splat_cloud_load_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____splat_cloud_load_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____splat_cloud_load_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__splat_hold_file",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} cloud\n@param {Real} format\n@param {Real} level\n@returns {Real}",
          "externalName": "__EXT_NATIVE____splat_hold_file",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__splat_hold_file",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____splat_held_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____splat_held_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____splat_held_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____splat_texture_info",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} cloud\n@param {Real} most\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____splat_texture_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____splat_texture_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____splat_texture_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____splat_texture_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____splat_texture_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____splat_sort_start",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____splat_sort_start",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____splat_sort_start",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____splat_sort_take",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____splat_sort_take",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____splat_sort_take",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__splat_sort_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sorter\n@returns {Real}",
          "externalName": "__EXT_NATIVE____splat_sort_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__splat_sort_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__splat_share_textures",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} context\n@param {Real} slots\n@returns {Real}",
          "externalName": "__EXT_NATIVE____splat_share_textures",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__splat_share_textures",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMSplat_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMSplat_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMSplat_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMSplat_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMSplat_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMSplat_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMSplat.js",
          "name": "GMSplat.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMSplat.dll",
          "name": "GMSplat.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMSplat.dylib",
          "name": "libGMSplat.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMSplat.so",
          "name": "libGMSplat.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMSplat.xcframework",
      "embed": 0,
      "name": "GMSplat.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMSplat",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMSplat",
    "path": "folders/GMSplat.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}