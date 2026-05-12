function param = hologramStar(dataset)
%HOLOGRAMSTAR - 初始化全息任务参数
    % 数据路径图
    %   ./data/hologram         全息任务
    %           |-pollen(mk)    颗粒模板库
    %           |-'dataset'     所生成的数据集
    %               |-net       网络存储路径
    %               |-data      数据集原始数据
    %                   |-D     颗粒场原始数据
    %                   |-mg    完整全息图原始数据
    %               |-test      测试集
    %                   |-input 测试集输入
    %                   |-label 测试集标签
    %               |-train     训练集
    %                   |-input 训练集输入
    %                   |-label 训练集标签
%
    warning('off')
    % 任务路径
    param.testPath = './data/hologram';
    % 数据集路径
    param.datasetPath = [param.testPath,'/',dataset];
    mkdir(param.datasetPath)
    % 网络结果路径
    param.netPath = [param.datasetPath,'/net'];
    mkdir(param.netPath)
    % 原始数据路径
    param.dataPath = [param.datasetPath,'/data'];
    mkdir(param.dataPath)
    param.dataPath_D = [param.dataPath,'/D'];
    mkdir(param.dataPath_D)
    param.dataPath_mg = [param.dataPath,'/mg'];
    mkdir(param.dataPath_mg)
    % 测试数据路径
    param.testPath = [param.datasetPath,'/test'];
    mkdir(param.testPath)
    param.testPath_input = [param.testPath,'/input'];
    mkdir(param.testPath_input)
    param.testPath_label = [param.testPath,'/label'];
    mkdir(param.testPath_label)
    % 训练数据路径
    param.trainPath = [param.datasetPath,'/train'];
    mkdir(param.trainPath)
    param.trainPath_input = [param.trainPath,'/input'];
    mkdir(param.trainPath_input)
    param.trainPath_label = [param.trainPath,'/label'];
    mkdir(param.trainPath_label)
    warning('on')
end