function x = dropP(y,x,xp,k)
%DROPP - 丢弃数据
%     K = sort(reshape(extractdata(y),[],1,size(y,3),size(y,4)),1);
%     K = K(ceil(height(K)*k),:,:,:);
%     K = pagemtimes(ones(size(y)),K);
%     x(y>K) = 0;
    if k == 0
        w = extractdata(y);
        k = graythresh(w);
    else
        x(y<k) = xp(y<k);
        x = x+0*y;
    end
end