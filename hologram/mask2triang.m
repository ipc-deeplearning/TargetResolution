function triang = mask2triang(mask)
    [x,y] = meshgrid(1:height(mask),1:width(mask));
    x = x(mask~=0)-ceil(height(mask)/2);
    y = y(mask~=0)-ceil(width(mask)/2);
    z = mask(mask~=0)/2;
    x = [x;x];
    y = [y;y];
    z = [z;-z];
    triang = delaunayTriangulation(x,y,z);
    K = convexHull(triang);
    triang = [{K},{triang}];
end