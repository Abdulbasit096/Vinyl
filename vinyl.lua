-- vinyl.lua
-- Handles rotation AND dynamic album-art cover-fill sizing.
-- Reads image dimensions from the file header (binary, no io.popen needed)
-- so the art always fills the circular hole regardless of aspect ratio.

local angle        = 0.0
local DEG_PER_FRAME = 0.9
local CX           = 100.0   -- vinyl centre X in skin coords (25 + 150/2)
local CY           = 85.0    -- vinyl centre Y in skin coords (10 + 150/2)
local HOLE         = 54      -- hole diameter in vinyl.png (150 * 0.36)

local last_cover   = ""
local last_title   = ""
local last_state   = -1

-- -----------------------------------------------------------------------
-- Read image dimensions from file header without any external process.
-- Supports JPEG and PNG (the two formats WindowsNowPlaying uses).
-- -----------------------------------------------------------------------
local function get_image_size(path)
    local f = io.open(path, "rb")
    if not f then return nil, nil end
    local buf = f:read(4096)   -- first 4KB covers most JPEG APP headers
    f:close()
    if not buf or #buf < 8 then return nil, nil end

    -- PNG: bytes 1-4 = \137PNG, width at bytes 17-20, height at bytes 21-24
    if buf:sub(1, 4) == "\137PNG" then
        if #buf < 24 then return nil, nil end
        local w = buf:byte(17)*16777216 + buf:byte(18)*65536 + buf:byte(19)*256 + buf:byte(20)
        local h = buf:byte(21)*16777216 + buf:byte(22)*65536 + buf:byte(23)*256 + buf:byte(24)
        return w, h
    end

    -- JPEG: SOI = FF D8, then scan segments for SOF (FF C0..CF)
    if buf:byte(1) == 0xFF and buf:byte(2) == 0xD8 then
        local i = 3
        while i <= #buf - 8 do
            if buf:byte(i) == 0xFF then
                local m = buf:byte(i + 1)
                -- SOF markers: C0-CF except C4 (DHT), C8 (JPG), CC (DAC)
                if m >= 0xC0 and m <= 0xCF
                   and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then
                    local h = buf:byte(i+5)*256 + buf:byte(i+6)
                    local w = buf:byte(i+7)*256 + buf:byte(i+8)
                    return w, h
                end
                -- Skip segment: length field is 2 bytes starting at i+2
                local len = buf:byte(i+2)*256 + buf:byte(i+3)
                i = i + 2 + len
            else
                i = i + 1
            end
        end
    end

    return nil, nil
end

-- -----------------------------------------------------------------------
-- Scale image so its smaller side = HOLE (CSS object-fit:cover behaviour),
-- centre it on (CX, CY), and push the new geometry to MeterAlbumArt.
-- -----------------------------------------------------------------------
local function apply_cover_fill(path)
    local iw, ih = get_image_size(path)
    if not iw or not ih or iw == 0 or ih == 0 then return end

    local scale = math.max(HOLE / iw, HOLE / ih)
    local sw    = math.floor(iw * scale + 0.5)
    local sh    = math.floor(ih * scale + 0.5)
    local ix    = math.floor(CX - sw / 2 + 0.5)
    local iy    = math.floor(CY - sh / 2 + 0.5)

    SKIN:Bang('[!SetOption MeterAlbumArt W "' .. sw .. '"]')
    SKIN:Bang('[!SetOption MeterAlbumArt H "' .. sh .. '"]')
    SKIN:Bang('[!SetOption MeterAlbumArt X "' .. ix .. '"]')
    SKIN:Bang('[!SetOption MeterAlbumArt Y "' .. iy .. '"]')
    SKIN:Bang('[!UpdateMeter MeterAlbumArt]')
end

-- -----------------------------------------------------------------------
function Initialize()
    angle      = 0.0
    last_cover = ""
    last_title = ""
    last_state = -1
end

function Update()
    -- Title: truncate to 12 chars, update variable
    local title = SKIN:GetMeasure('MeasureTitle'):GetStringValue(0, 1.0, 0, false)
    if title and title ~= last_title then
        last_title = title
        local t = title
        if #t > 12 then t = t:sub(1, 12) .. "..." end
        SKIN:Bang('[!SetVariable TrackTruncated "' .. t .. '"]')
        SKIN:Bang('[!UpdateMeter MeterTrackName]')
    end

    -- Cover-fill: re-size album art whenever the cover path changes
    local cover = SKIN:GetMeasure('MeasureCover'):GetStringValue(0, 1.0, 0, false)
    if cover and cover ~= "" and cover ~= last_cover then
        last_cover = cover
        apply_cover_fill(cover)
    end

    -- Play/pause icon swap — fires only on state change
    local state = SKIN:GetMeasure('MeasureState'):GetValue()
    if state ~= last_state then
        last_state = state
        if state == 1 then
            SKIN:Bang('[!HideMeter MeterPlay][!ShowMeter MeterPause][!Redraw]')
        else
            SKIN:Bang('[!ShowMeter MeterPlay][!HideMeter MeterPause][!Redraw]')
        end
    end

    -- Rotation: only when playing (State == 1)
    if state ~= 1 then return end

    angle = angle + DEG_PER_FRAME
    if angle >= 360.0 then angle = angle - 360.0 end

    local rad   = math.rad(angle)
    local cos_a = math.cos(rad)
    local sin_a = math.sin(rad)

    local m11 = cos_a;  local m12 = sin_a
    local m21 = -sin_a; local m22 = cos_a
    local m31 = CX * (1.0 - cos_a) + CY * sin_a
    local m32 = CY * (1.0 - cos_a) - CX * sin_a

    local matrix = string.format(
        "%.6f;%.6f;%.6f;%.6f;%.6f;%.6f",
        m11, m12, m21, m22, m31, m32
    )

    SKIN:Bang('[!SetOption MeterVinyl    TransformationMatrix "' .. matrix .. '"]')
    SKIN:Bang('[!SetOption MeterAlbumArt TransformationMatrix "' .. matrix .. '"]')
    SKIN:Bang('[!UpdateMeter MeterVinyl]')
    SKIN:Bang('[!UpdateMeter MeterAlbumArt]')
end
