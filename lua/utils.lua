local utils = {}

--- @param rectA Rect
---
function utils.IsRectinRect(rectA, rectB)
    if rectA.right < rectB.left or rectB.right < rectA.left then
        return false
    end

    -- Check if one rectangle is completely above or below the other
    if rectA.bottom < rectB.top or rectB.bottom < rectA.top then
        return false
    end

    -- Rectangles overlap
    return true
end
