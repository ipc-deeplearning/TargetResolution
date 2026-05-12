function K = matchtype(x,net,y,w)
%MATCHTYPE - 匹配种类
    p = 0;
    X = dlarray(x{1},'SSCB');
    [yc{1,1},yc{1,2},yc{1,3},yc{1,4}] = forward(net,X,'Outputs', ...
        {'Encoder0-Res-relub','Encoder1-Res-relub', ...
        'Encoder2-Res-relub','Encoder3-Res-relub',});
    yc = cellfun(@extractdata,yc,'UniformOutput',false);
    if canUseGPU && p
        yc = cellfun(@gpuArray,yc,'UniformOutput',false);
        y = cellfun(@gpuArray,y,'UniformOutput',false);
    end
    for i = 1:4
        for k = 1:3
            temp = [];
            for j = 1:width(yc{i})
                tx = [yc{i}(:,j:end,:),yc{i}(:,1:j-1,:)];
                ty = y{k,i};
                temp{j} = (size(tx,3)*sum(tx.*ty,3)-sum(tx,3).*sum(ty,3))./...
                    (sqrt(size(tx,3).*sum(tx.^2,3)-(sum(tx,3)).^2).*...
                    sqrt(size(ty,3).*sum(ty.^2,3)-(sum(ty,3)).^2));
            end
            alpha{i,k} = cat(3,temp{:});
        end
        b = width(x{1})/size(alpha{i,k},3);
        alpha(i,:) = cellfun(@(x) repelem(x,1,1,b),alpha(i,:),'UniformOutput',false);
    end
    w = cellfun(@(x) find(x==1),w,'UniformOutput',false);
    alpha = cellfun(@(x) reshape(x,[],size(x,3)),alpha,'UniformOutput',false);
    alpha = alpha';
    alpha = [alpha;alpha(1,:)];
    for i = 1:3
        temp1 = cellfun(@(x,y) y(x,:),w(i,:),alpha(i,:),'UniformOutput',false);
        temp1 = cat(1,temp1{:});
        temp1 = mean(temp1,1);
        temp2 = cellfun(@(x,y) y(x,:),w(i,:),alpha(i+1,:),'UniformOutput',false);
        temp2 = cat(1,temp2{:});
        temp2 = mean(temp2,1);
        K{i} = [temp1;temp2];
    end
    temp = [];
    for i = 1:3
        temp{i} = cellfun(@(x,y) y(x,:),w(4,:),alpha(i,:),'UniformOutput',false);
        temp{i} = cat(1,temp{i}{:});
        temp{i} = mean(temp{i},1);
    end
    K{4} = cat(1,temp{:});
end