function I = modeldepth_adjust(K,F)
    arguments
        K
        F = @adfun_sphere
    end
    K = K~=0;
    D = nan(size(K));
    r = 0;
    while any(K,'all')
        r = r+1;
        T = imerode(K,[0,1,0;1,1,1;0,1,0]);
        D(T~=K) = r;
        K = T;
    end
    R = max(D,[],'all'); % 最大半径
    D = R-D;
    D(~isnan(D)) = F(D(~isnan(D)),R);
    I = fillmissing(D,"constant",0);
end

function D = adfun_exp(r,R,maxdep,mindep)
    arguments
        r
        R
        maxdep = 20 % um
        mindep = 1 % um
    end
    k = log(maxdep+1-mindep)/R;
    D = (maxdep+1)-exp(k*r);
end

function D = adfun_sphere(r,R)
    D = sqrt(R.^2-r.^2);
end

function D = adfun_inf
    D = inf;
end