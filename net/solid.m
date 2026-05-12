function net = solid(net)
%SOLID - 固化网络参数
    for i = 1:numel(net.Layers)
        temp = net.Layers(i);
        pp = properties(temp);
        W = cellfun(@(x) contains(x,'LearnRateFactor'),...
                    pp,'UniformOutput',false);
        W = find(cell2mat(W) == 1);
        if isempty(W) || ...
            strcmp(temp.Name(1:7),'Decoder') || ...
            strcmp(temp.Name(1:6),'outEnd')
            continue
        end
        for j = 1:numel(W)
            temp.(pp{W(j)}) = 0;
        end
        net = replaceLayer(net,temp.Name,temp);
    end
end