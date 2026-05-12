function r = resultMask(result)
%RESULTMASK - 掩膜网络结果

    
    result = cellfun(@double,result,'UniformOutput',false);
    r.RMSE = cellfun(@(x,y) rmse(x,y,'all'), ...
        result(:,1),result(:,2),'UniformOutput',false);
    r.RMSEpol = mean(cell2mat(r.RMSE));
    r.RMSEpol01 = cellfun(@(x,y) rmse(round(x),y,'all'), ...
        result(:,1),result(:,2),'UniformOutput',false);
    r.RMSEpol01 = mean(cell2mat(r.RMSEpol01));
    r.Rerror = cellfun(@(x,y) mean(abs(sum(round(x))-sum(y))), ...
        result(:,1),result(:,2),'UniformOutput',false);
    r.Rerror = mean(cell2mat(r.Rerror));
    rt = cellfun(@imgDatapol2cart,result,'UniformOutput',false);
    rt = cellfun(@round,rt,'UniformOutput',false);
    r.RMSEcart01 = cellfun(@(x,y) rmse(round(x),y,'all'), ...
        rt(:,1),rt(:,2),'UniformOutput',false);
    r.RMSEcart01 = mean(cell2mat(r.RMSEcart01));
    r.confusion = cellfun(@(x,y) [sum(x.*y,'all'),...
        sum(x.*(~y),'all');sum((~x).*y,"all"),sum((~x).*(~y),"all")], ...
        rt(:,1),rt(:,2),'UniformOutput',false);
    r.confusion = mean(cat(3,r.confusion{:}),3);
    r.IoU = r.confusion(1)./sum(r.confusion(1:3));

end