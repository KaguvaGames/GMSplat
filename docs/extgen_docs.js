/**
 * @function_partial splat_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial splat_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial splat_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial splat_get_cloud_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_shutdown
 * @function_end
 */

/**
 * @function_partial splat_cloud_exists
 * @param {Real} cloud
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial splat_cloud_destroy
 * @param {Real} cloud
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_cloud_copy
 * @param {Real} cloud
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_cloud_get_info
 * @param {Real} cloud
 * @returns {Struct.SplatInfo}
 * @function_end
 */

/**
 * @function_partial splat_cloud_get_size
 * @param {Real} cloud
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_cloud_transform
 * @param {Real} cloud
 * @param {Array[Real]} matrix
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_cloud_crop_box
 * @param {Real} cloud
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Bool} inside
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_cloud_crop_ball
 * @param {Real} cloud
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} radius
 * @param {Bool} inside
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_cloud_remove_faint
 * @param {Real} cloud
 * @param {Real} alpha
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_cloud_reduce
 * @param {Real} cloud
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_cloud_append
 * @param {Real} cloud
 * @param {Real} second
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial splat_cloud_raycast
 * @param {Real} cloud
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} dx
 * @param {Real} dy
 * @param {Real} dz
 * @param {Real} distance
 * @param {Real} solid
 * @returns {Struct.SplatHit}
 * @function_end
 */

/**
 * @function_partial __splat_cloud_load
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} format
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __splat_cloud_load_async
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} format
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __splat_hold_file
 * @param {Real} cloud
 * @param {Real} format
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __splat_held_read
 * @param {Buffer} destination
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __splat_texture_info
 * @param {Real} cloud
 * @param {Real} most
 * @returns {Array[Real]}
 * @function_end
 */

/**
 * @function_partial __splat_texture_write
 * @param {Real} cloud
 * @param {Real} width
 * @param {Real} height
 * @param {Buffer} destination
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __splat_sort_start
 * @param {Real} sorter
 * @param {Real} cloud
 * @param {Array[Real]} view
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __splat_sort_take
 * @param {Real} sorter
 * @param {Bool} wait
 * @param {Buffer} destination
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __splat_sort_free
 * @param {Real} sorter
 * @function_end
 */

/**
 * @function_partial __splat_share_textures
 * @param {Real} context
 * @param {Real} slots
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial SplatInfo
 * @member {Real} count
 * @member {Real} format
 * @member {Real} degree
 * @member {Real} version
 * @member {Array[Real]} bounds
 * @member {Array[Real]} focus
 * @struct_end
 */

/**
 * @struct_partial SplatHit
 * @member {Real} distance
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Real} colour
 * @struct_end
 */

/**
 * @enum_partial SplatError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member OutOfMemory
 * @member BufferTooSmall
 * @member InvalidData
 * @member DamagedData
 * @member NotPossible
 * @member Busy
 * @member TooLarge
 * @enum_end
 */

/**
 * @enum_partial SplatFormat
 * @member Auto
 * @member Ply
 * @member Splat
 * @member Spz
 * @enum_end
 */

