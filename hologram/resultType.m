function r = resultType(R)
%RESULTTYPE - 分类网络结果
    predV = cellfun(@maxindex,R(:,1),'UniformOutput',false);
    predV = cell2mat(predV);
    trueV = cellfun(@double,R(:,2),'UniformOutput',false);
    trueV = cell2mat(trueV);
    r.acc = sum(predV==trueV)/numel(predV);
    r.confusion = zeros(3);
    for i = 1:3
        for j = 1:3
            r.confusion(i,j) = sum(trueV==i & predV==j);
        end
    end
    r.pre = diag(r.confusion)./(sum(r.confusion)');
    r.pre_mean = sum(r.pre.*sum(r.confusion,2))/sum(r.confusion,'all');
    r.recall = diag(r.confusion)./sum(r.confusion,2);
    r.recall_mean = sum(r.recall.*sum(r.confusion,2))/sum(r.confusion,'all');
    r.F1 = 2*r.pre_mean*r.recall_mean/(r.pre_mean+r.recall_mean);
end