function w = discardW(x1,x2)
%DISCARDW - 相关系数矩阵   
    x1 = extractdata(x1);
    x20 = extractdata(x2);
    type = 'Pearson';
    switch type
        case 'vecnorm'
            w = x1 - x20;
            w = vecnorm(w,2,3);
        case 'Pearson'
            x1_m = mean(x1,3);
            x20_m = mean(x20,3);
            x1 = x1-x1_m;
            x20 = x20-x20_m;
            w = sum(x1.*x20,3)./sqrt(sum(x1.^2,3).*sum(x20.^2,3));
            w = abs(w);
    end
    w = repmat(w,1,1,size(x1,3),1);
    w = w+0*x2;
    w = dlarray(w,'SSCB');
end