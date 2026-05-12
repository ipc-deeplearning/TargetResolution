function O = getPOL(I,x,y)
    r = 26;
    for i = 1:numel(x)
        O{i} = imgDatacart2pol(I,[x(i),y(i)],[0,r]);
    end
end