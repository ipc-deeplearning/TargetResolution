function x = randsitacut(x,w,k)
%RANDSITACUT - 极坐标随机角度平移
    if nargin==2
        k = unidrnd(size(x,2)-1);
    end
    x = cat(2,x(:,k+1:end,:),x(:,1:k,:));
    x = mat2cell(x,height(x),width(x),w);
    x = squeeze(x)';
end