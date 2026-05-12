function data = getSamplesData(datapath,pathes)
%GETSAMPLESDATA - 获取样本详细数据
    load(datapath)
    pathes = cellfun(@(x) strsplit(x,{'\','/'}),pathes,'UniformOutput',false);
    pathes = cellfun(@(x) [str2double(x{end}(2:3)),str2double(x{end}(5:9))],...
        pathes,'UniformOutput',false);
    pathes = cell2mat(pathes);
    data = [];
    for i = 1:height(pathes)
        data = [data;D{pathes(i,1)}(pathes(i,2),:)];
    end
end