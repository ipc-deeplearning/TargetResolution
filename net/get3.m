function out = get3(x,i)
    out = imread(x);
    out = im2double(out(:,:,i));
end