function outputTip(par)
    %OUTPUTTIP - 命令行显示进度
    %   此函数在命令行显示进度
    %
    %   outputTip('num',num,'tip',tip,'N',N,'O',O) 重置
    %   outputTip('tip',tip,'N',N,'O',O) 按照tip自动索引
    %   outputTip('num',num,'N',N,'O',O) 按照序号索引
    %
    %   名称-值参数
    %       num - 序号
    %           'auto' | double(1,1)
    %       tip - 提示
    %           char
    %       N - 进度
    %           double(1,1)
    %       O - 总数
    %           double(1,1)
    arguments
        par.num = 'auto' % 序号
        par.tip = []
        par.N = []
        par.O = []
    end
    global Tip
    if strcmp(par.num,'auto')
        w = cell2mat(cellfun(@(x) strcmp(x,par.tip),Tip(:,1),'UniformOutput',false));
        w = find(w==1);
        if isempty(w)
            num = height(Tip)+1;
        else
            num = w;
        end
    elseif ~isempty(par.tip)
        num = par.num;
        Tip{num,2} = [];
        Tip{num,3} = [];
    else
        num = par.num;
    end

    if ~isempty(par.tip)
        Tip{num,1} = par.tip;
    end

    if ~isempty(par.N)
        Tip{num,2} = par.N;
    end

    if ~isempty(par.O)
        Tip{num,3} = par.O;
    end

    tt = [];
    for i = 1:num-1
        tt = [tt,'    '];    
    end
    tt = [tt,'|-->'];
    tt = [tt,Tip{num,1},':',num2str(Tip{num,2}),'/',num2str(Tip{num,3})];
    disp(tt)
end