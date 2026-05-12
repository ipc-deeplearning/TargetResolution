classdef PLMsimulate
%PLMSIMULATE - 2D points & lines & masks simulator
%
%   Copyright PIC 2024.7.30

    properties
        % Size - size of generated image
        %   An array with size 1*2. The first element is width of images,
        %   the second element is height of images.
        %   See also: PLMsimulate.
        Size = [512,512]

        % Num - number of generated datastore
        %   An array with only one element, set the scale of datastore.
        %   See also: PLMsimulate.
        Num = 100

        % Points - parameters related to points image
        %   A struct records parameters related to points image.
        %   The struct has two fields:
        %       num     - number of points in each image.
        %       r       - radius of each points.
        %   See also: PLMsimulate, PLMsimulate.genPoints.
        Points

        % Lines - parameters related to lines image
        %   A struct records parameters related to lines image.
        %   The struct has two fields at first, other fildes can be added
        %   by addLine2 or addLine3:
        %       num     - number of lines in each image when generating
        %                 1st~3rd lines, number of points defining
        %                 voronoi lines when generating 4th lines.
        %       r       - the half radiu of each lines.
        %       L2      - the parameters of the second lines(cytoskeleton).
        %                 It need to be added by addLines2 or genLines2.
        %       L2.numPoints    - the number of points using for defining
        %                         the second lines(curve).
        %       L2.rangeEnd     - the range of movable point, it's a
        %                         proportionality coefficient in (0,1].
        %                         When setting the coefficient 1, the
        %                         movable point can moving in range of 3
        %                         times length. When setting the
        %                         coefficient <1, the range will multiply
        %                         by this coefficient.
        %       L2.minlengthSkeleton
        %                       - the minimum branch length when using
        %                         bwskel extracting curve skeleton.
        %       L2.ampNoise     - the amplitude of noise added to curve.
        %                         When this coefficient is 0, it will not
        %                         add noise to curve, the curve will be
        %                         fully resolvable.
        %       L3      - the parameters of the third lines(helix). It need
        %                 to be added by addLines3 or genLines3.
        %       L3.length       - the length of the third line(helix).
        %       L3.numW         - the number of frequences using to
        %                         simulate the third line(helix).
        %       L3.rangW        - the range of period, it will confirm the
        %                         frequences at the same time.
        %       L3.rangA        - the range of trigonometric functions' amplitude.
        %   See also: PLMsimulate, PLMsimulate.addLines2,
        %             PLMsimulate.addLines3, PLMsimulate.genLines1, 
        %             PLMsimulate.genLines2, PLMsimulate.genLines3,
        %             PLMsimulate.genLines4.
        Lines 

        % Masks - parameters related to mask image
        Masks

        % Degenerate - parameters of degeneration module
        %   A struct records parameters related to degenerate module.
        %   The struct has three fields, it needs generating by
        %   addDegenerate.
        %       dx      - pixel size.
        %       lamda   - optical wavelength.
        %       NA      - numerical aperture of imaging system.
        %   See also: PLMsimulate, PLMsimulate.addDegenerate,
        %             PLMsimulate.DegeneratePic.
        Degenerate

        % Structured - parameters of structed module
        %   A strut records parameters related to structured module.
        %   The struct has two fields, it needs generating by
        %   addStructured.
        %       theta   - phase of structured light.
        %       rho_a   - parameters related to Abbe diffraction limit.
        %   See also: PLMsimualte, PLMsimulate.addStructured,
        %             PLMsimulate.StructuredLight,
        %             PLMsimulate.StructuredReconstruct.
        Structured

        % Holograph - parameters of holograph module
        %   A struct records parameters related to holograph module.
        %   The struct has four fields, it needs generating by
        %   addHolograph.
        %       z - Diffraction distance(m), when z>0 caculating image
        %       forward diffraction, when z<0 caculating image holographic
        %       reconstruction.
        %       pixelsize - pixel size(m)
        %       FWHM - half-width(m), display the coherence of the light
        %       source, when FWHM=0 represents completely coherent light.
        %       lamda - wave length(m)
        Holograph
    end

    methods
        %% Model Parameters Addition Function
        function this = PLMsimulate(par)
        %PLMSIMULATE - create PLMsimulate class
        %   
        %   PLM = PLMsimulate  returns PLMsimulate class for simulated.
        %   PLM = PLMsimulate(Name,Value)  returns PLMsimulate class for
        %   simulated by one or more name-value arguments.
            arguments
                par.Size = [512,512];
                par.Num = 100;
                par.Points_num = 100;
                par.Points_size = sqrt(2);
                par.Lines_num = 20;
                par.Lines_size = 1;
                par.Masks_num = 20;
            end
            this.Size = par.Size;
            this.Num = par.Num;
            this.Points.num = par.Points_num;
            this.Points.r = par.Points_size;
            this.Lines.num = par.Lines_num;
            this.Lines.r = par.Lines_size;
            this.Masks.num = par.Masks_num;
        end

        function this = addDegenerate(this,par)
        %ADDDEGENERATE - add parameters of degeneration module
        %
        %   PLM = addDegenerate(PLM)  returns PLM with degeneration
        %   parameters.
        %   PLM = addDegenerate(_,Name,Value)  returns PLM with
        %   degeneration parameters by one or more name-value arguments.
        %
        %   Name - Value:
        %       dx - pixel size(nm)
        %       lamda - wave length(nm)
        %       NA - numerical aperture of optical system
        %
        %   See also: PLMsimualte, PLMsimulate.Degenerate,
        %   PLMsimulate.DegeneratePic. 
            arguments
                this
                par.dx = 10 % nm
                par.lamda = 248 % nm
                par.NA = 0.9
            end
            this.Degenerate.dx = par.dx;
            this.Degenerate.lamda = par.lamda;
            this.Degenerate.NA = par.NA;
        end

        function this = addStructured(this,par)
        %ADDSTRUCTURED - add parameters of structured light module
        %
        %   PLM = addStructured(PLM)  returns PLM with structured light
        %   parameters.
        %   PLM = addStructured(_,Name,Value)  returns PLM with
        %   structured light parameters by one or more name-value
        %   arguments.The parameters of degeneration parameters will also
        %   changed.
        %
        %   Name - Value:
        %       theta - phase of structured light
        %       dx - pixel size(nm)
        %       lamda - wave length(nm)
        %       NA - numerical aperture of optical system
        %
        %   See also: PLMsimualte, PLMsimulate.Structured,
        %   PLMsimulate.Degenerate, PLMsimulate.StructuredLight,
        %   PLMsimulate.StructuredReconstruct. 
            arguments
                this
                par.theta = [0, pi/3, 2*pi/3]
                par.dx = 10 % nm
                par.lamda = 248 % nm
                par.NA = 0.9
            end
            this.Structured.theta = par.theta;
            this.Structured.rho_a = 2*pi*par.NA/par.lamda;
            this = this.addDegenerate('dx',par.dx, ...
                'lamda',par.lamda,'NA',par.NA);
        end

        function this = addHolograph(this,par)
        %ADDHOLOGRAPH - add parameters of holographic module
        %
        %   PLM = addHolograph(PLM)  returns PLM with holographic
        %   parameters.
        %   PLM = addHolograph(_,Name,Value)  returns PLM with
        %   holographic parameters by one or more name-value arguments.
        %
        %   Name - Value:
        %       z - Diffraction distance(m)
        %       pixelsize - pixel size(m)
        %       FWHM - half-width(m)
        %       lamda - wave length(m)
        %
        %   See also: PLMsimulate, PLMsimulate.HolographPic.
            arguments
                this
                par.z (1,:) = 3*10^(-3) % m
                par.pixelsize (1,:) {mustBePositive} = 1.85*10^(-6) % m
                par.FWHM (1,:) = 0 % m
                par.lamda (1,:) {mustBePositive} = 0.532*10^(-6) % m
            end
            this.Holograph.z = par.z;
            this.Holograph.pixelsize = par.pixelsize;
            this.Holograph.FWHM = par.FWHM;
            this.Holograph.lamda = par.lamda;
        end

        function this = addLines2(this,par)
        %ADDLINES2 - add parameters of the second lines(cytoskeleton)
        %
        %   PLM = addLines2(PLM)  returns PLM with the second lines'
        %   parameters.
        %   PLM = addLines2(_,Name,Value)  returns PLM with the second
        %   lines' parameters by one or more name-value arguments.
        %
        %   Name - Value:
        %       numPoints - number of points to define curve(>=2)
        %       rangeEnd - range of end point, it decide curvature of
        %       curve, the smaller the curve straighter(<=1)
        %       minlengthSkeleton - min length of Skeleton branch, adjust
        %       this to get the only brach
        %       ampNoise - amplitude of Noise, it helps create rand swing
        %       of curve
        %
        %   See also: PLMsimualte, PLMsimulate.Lines, PLMsimulate.genLines2. 
            arguments
                this
                par.numPoints = 3
                par.rangeEnd = 1
                par.minlengthSkeleton = 10
                par.ampNoise = 1;
            end
            this.Lines.L2.numPoints = par.numPoints;
            this.Lines.L2.rangeEnd = par.rangeEnd;
            this.Lines.L2.minlengthSkeleton = par.minlengthSkeleton;
            this.Lines.L2.ampNoise = par.ampNoise;
        end

        function this = addLines3(this,par)
        %ADDLINES3 - add parameters of the third lines(helix)
        %
        %   PLM = addLines3(PLM)  returns PLM with the third lines'
        %   parameters. 
        %   PLM = addLines3(_,Name,Value)  returns PLM with the third
        %   lines' parameters by one or more name-value arguments.
        %
        %   Name - Value:
        %       length - length range of the curve
        %       numW - number of curve's frequency
        %       rangeW - range of curve's frequency
        %       rangA - range of curve's amplitude
        %
        %   See also: PLMsimualte, PLMsimulate.Line, PLMsimulate.genLines3.
            arguments
                this
                par.length = [300,100]
                par.numW = 3
                par.rangeW = [40,10]
                par.rangeA = [2,8]
            end
            this.Lines.L3.length = par.length;
            this.Lines.L3.numW = par.numW;
            this.Lines.L3.rangW = par.rangeW;
            this.Lines.L3.rangA = par.rangeA;
        end

        %% Pictures Generation Function
        function DS = genPoints(this,P,S)
        %GENPOINTS - generate real points pictures
        %
        %   DS = genPoints(PLM)  returns datastore with real points
        %   pictures.
        %   DS = genPoints(PLM,P,S)  returns datastore with real points
        %   pictures using information in P. P records the position, S
        %   records the size. P and S should be 3D matrice, which 1st dim
        %   represente point number in each image and 3th dim represente
        %   image number in datastore.
        %
        %   See also: PLMsimualte, PLMsimulate.Points,
        %   PLMsimulate.throwPoints.
            arguments
                this 
                P = []
                S = []
            end
            if isempty(P)
                P = [randi(this.Size(1),this.Points.num,1,this.Num),...
                    randi(this.Size(2),this.Points.num,1,this.Num)];
            end
            if isempty(S)
                if numel(this.Points.r) == 1
                    S = this.Points.r*ones(this.Points.num,1,this.Num);
                else
                    S = rescale(rand(this.Points.num,1,this.Num), ...
                        min(this.Points.r),max(this.Points.r),"InputMin",0,"InputMax",1);
                end
            end
            Points = [P,S];
            Points = mat2cell(Points,height(Points),width(Points),ones(1,size(Points,3)));
            DS = signalDatastore(Points);
            DS = transform(@(x) this.throwPoints(x),DS);
        end

        function DS = genLines1(this,P,S)
        %GENLINES1 - generate real straight lines pictures
        %
        %   DS = genLines1(PLM)  returns datastore with real straight lines
        %   pictures.
        %   DS = genLines1(PLM,P,S)  returns datastore with real straight
        %   lines pictures using information in P. P records 2 points'
        %   position (x1,x2,y1,y2) using to define straight lines, S
        %   records the size. P and S should be 3D matrice, which 1st dim
        %   represente line number in each image and 3th dim represente
        %   image number in datastore. 
        %
        %   See also: PLMsimualte, PLMsimulate.Lines,
        %   PLMsimulate.throwLines1. 
            arguments
                this 
                P = []
                S = []
            end
            if isempty(P)
                P = [randi(this.Size(1),this.Lines.num,2,this.Num),...
                    randi(this.Size(2),this.Lines.num,2,this.Num)];
            end
            if isempty(S)
                if numel(this.Lines.r) == 1
                    S = this.Lines.r*ones(this.Lines.num,1,this.Num);
                else
                    S = rescale(rand(this.Lines.num,1,this.Num), ...
                        min(this.Lines.r),max(this.Lines.r),"InputMin",0,"InputMax",1);
                end
            end
            Lines = [P,S];
            Lines = mat2cell(Lines,height(Lines),width(Lines),ones(1,size(Lines,3)));
            DS = signalDatastore(Lines);
            DS = transform(@(x) this.throwLines1(x),DS);
        end

        function [DS,this] = genLines2(this,k)
        %GENLINES2 - generate real second lines(cytoskeleton) pictures
        %
        %   DS = genLines2(PLM)  returns datastore with real second
        %   lines(cytoskeleton) pictures.
        %   DS = genLines2(PLM,k)  returns datastore with real second
        %   lines(cytoskeleton) pictures, which defined by k points.
        %   [DS,PLM] = genLines2(_)  returns datastore and PLMsimulate
        %   class which contains parameters of second lines.
        %
        %   See also: PLMsimualte, PLMsimulate.Lines,
        %   PLMsimulate.throwLines2. 
            arguments
                this
                k = 3
            end
            if ~isfield(this.Lines,'L2')
                this = this.addLines2;
            end
            this.Lines.L2.numPoints = k;
            Lines = [randi(this.Size(1),this.Lines.num,k,this.Num),...
                randi(this.Size(2),this.Lines.num,k,this.Num),...
                randi(3,this.Lines.num,1,this.Num),...
                randi(4,this.Lines.num,1,this.Num)];
            Lines = mat2cell(Lines,height(Lines),width(Lines),ones(1,size(Lines,3)));
            DS = signalDatastore(Lines);
            DS = transform(@(x) this.throwLines2(x,k),DS);
        end
        
        function [DS,this] = genLines3(this)
        %GENLINES3 - generate real third lines(helix) pictures
        %
        %   DS = genLines3(PLM)  returns datastore with real third
        %   lines(helix) pictures.
        %   [DS,PLM] = genLines(PLM)  returns datastore and PLMsimulate
        %   class which contains parameters of third lines.
        %
        %   See also: PLMsimualte, PLMsimulate.Lines,
        %   PLMsimulate.throwLines3. 
            if ~isfield(this.Lines,'L3')
                this = this.addLines3;
            end
            Lines = [this.Lines.L3.length(1)+...
                randi(this.Lines.L3.length(2),this.Lines.num,1,this.Num),...
                2*pi./(this.Lines.L3.rangW(1)+...
                randi(this.Lines.L3.rangW(2),this.Lines.num,this.Lines.L3.numW,this.Num))...
                this.Lines.L3.rangA(1)+...
                randi(this.Lines.L3.rangA(2),this.Lines.num,this.Lines.L3.numW,this.Num)];
            Lines = mat2cell(Lines,height(Lines),width(Lines),ones(1,size(Lines,3)));
            DS = signalDatastore(Lines);
            DS = transform(@(x) this.throwLines3(x),DS);
        end

        function DS = genLines4(this)
        %GENLINES4 - generate real voronoi lines pictures
        %
        %   DS = genLines4(PLM)  returns datastore with real voronoi lines
        %   pictures.
        %
        %   See also: PLMsimualte, PLMsimulate.Lines,
        %   PLMsimulate.throwLines4. 
            Lines = [randi(this.Size(1),this.Lines.num,1,this.Num),...
                randi(this.Size(2),this.Lines.num,1,this.Num)];
            Lines = mat2cell(Lines,height(Lines),width(Lines),ones(1,size(Lines,3)));
            DS = signalDatastore(Lines);
            DS = transform(@(x) this.throwLines4(x),DS);
        end

        % function DS = genLines5(this)
        % %GENLINES5 - generate real cell lines pictures
        % %
        % %   DS = genLines5(PLM)  returns datastore with real cell lines
        % %   pictures.
        % %
        % %   See also: PLMsimulate.Lines, PLMsimulate.throwLines5.
        %     Lines = [randi(this.Size(1),this.Lines.num,1,this.Num),...
        %         randi(this.Size(2),this.Lines.num,1,this.Num)];
        %     Lines = mat2cell(Lines,height(Lines),width(Lines),ones(1,size(Lines,3)));
        %     DS = signalDatastore(Lines);
        %     DS = transform(@(x) this.throwLines5(x),DS);
        % end

        %% Extra Algorithm Function
        function DS = DegeneratePic(this,DS)
        %DEGENERATEPIC - apply degenerate module to picture
        %
        %   DS = DegeneratePic(PLM,DS)  returns datastore with degenerate
        %   module.
        %
        %   See also: PLMsimualte, PLMsimulate.Degenerate,
        %   PLMsimulate.addDegenerate. 
            if isempty(this.Degenerate)
                this = this.addDegenerate;
            end
            [X,Y] = ndgrid((1-this.Size(1))/2:(this.Size(1)-1)/2, ...
                (1-this.Size(2))/2:(this.Size(2)-1)/2);
            X = X*this.Degenerate.dx;
            Y = Y*this.Degenerate.dx;
            Rho = sqrt(X.^2+Y.^2);
            rho_a = 2*pi*this.Degenerate.NA/this.Degenerate.lamda;
            h = (2*besselj(1,Rho.*rho_a)./(Rho.*rho_a)).^2;
            try
                DS = transform(@(x) conv2(x,h,'same'),DS);
            catch
                DS = mat2cell(DS,height(DS),width(DS),ones(1,size(DS,3)));
                DS = cellfun(@(x) conv2(x,h,'same'),DS,'UniformOutput',false);
                DS = cat(3,DS{:});
            end
        end

        function DS = StructuredLight(this,DS)
        %STRUCTUREDLIGHT - apply structured light to picture
        %
        %   DS = StructuredLight(PLM,DS)  returns datastore(image) with
        %   structed light.
        %
        %   See also: PLMsimualte, PLMsimulate.Structured,
        %   PLMsimulate.addStructured, PLMsimulate.DegeneratePic.
            if isempty(this.Structured)
                this = this.addStructured;
            end
            [X,Y] = ndgrid((1-this.Size(1))/2:(this.Size(1)-1)/2, ...
                (1-this.Size(2))/2:(this.Size(2)-1)/2);
            X = X.*this.Degenerate.dx;
            Y = Y.*this.Degenerate.dx;
            kx_il = this.Structured.rho_a.*cos(this.Structured.theta);       
            ky_il = this.Structured.rho_a.*sin(this.Structured.theta);
            il_c = 1+...
            cos(pagemtimes(reshape(kx_il,[1,1,numel(this.Structured.theta)]), ...
                repmat(X,[1,1,numel(this.Structured.theta)])) ...
                +pagemtimes(reshape(ky_il,[1,1,numel(this.Structured.theta)]), ...
                repmat(Y,[1,1,numel(this.Structured.theta)])));
            il_s = 1+...
            sin(pagemtimes(reshape(kx_il,[1,1,numel(this.Structured.theta)]), ...
                repmat(X,[1,1,numel(this.Structured.theta)])) ...
                +pagemtimes(reshape(ky_il,[1,1,numel(this.Structured.theta)]), ...
                repmat(Y,[1,1,numel(this.Structured.theta)])));
            try
                DS_c = transform(@(x) il_c.*repmat(x,[1,1,numel(this.Structured.theta)]),DS);
                DS_s = transform(@(x) il_s.*repmat(x,[1,1,numel(this.Structured.theta)]),DS);
                DS = transform(@(x,y) {this.DegeneratePic(x),this.DegeneratePic(y)},DS_c,DS_s);
            catch
                DS_c = il_c.*repmat(DS,[1,1,numel(this.Structured.theta)]);
                DS_s = il_s.*repmat(DS,[1,1,numel(this.Structured.theta)]);
                DS = {this.DegeneratePic(DS_c),this.DegeneratePic(DS_s)};
            end
        end

        function DS = StructuredReconstruct(this,DS_base,DS_str)
        %STRUCTUREDRECONSTRUCT - structured light pictures reconstruction
        %
        %   DS = StructuredReconstruct(PLM,DS_base,DS_str)  returns
        %   datastore which reconstruct from structured light pictures
        %
        %   See also: PLMsimualte, PLMsimulate.Degenerate,
        %   PLMsimulate.Structured, PLMsimulate.fftshiftn,
        %   PLMsimulate.spectrumCut. 
            [X,Y] = ndgrid((1-this.Size(1))/2:(this.Size(1)-1)/2, ...
                (1-this.Size(2))/2:(this.Size(2)-1)/2);
            X = X.*this.Degenerate.dx;
            Y = Y.*this.Degenerate.dx;
            kx_il = this.Structured.rho_a.*cos(this.Structured.theta);       
            ky_il = this.Structured.rho_a.*sin(this.Structured.theta);
            try
                Rec_p = transform(@(x,y) ((y{1}-repmat(x,[1,1,size(y{1},3)])) ...
                    +1i*(y{2}-repmat(x,[1,1,size(y{2},3)]))).* ...
                    exp(-1i.*(reshape(kx_il,[1,1,size(y{1},3)]).*repmat(X,[1,1,size(y{1},3)]) ...
                    +reshape(ky_il,[1,1,size(y{1},3)]).*repmat(Y,[1,1,size(y{1},3)])))...
                    ,DS_base,DS_str);
                Rec_n = transform(@(x,y) ((y{1}-repmat(x,[1,1,size(y{1},3)])) ...
                    -1i*(y{2}-repmat(x,[1,1,size(y{2},3)]))).* ...
                    exp(1i.*(reshape(kx_il,[1,1,size(y{1},3)]).*repmat(X,[1,1,size(y{1},3)]) ...
                    +reshape(ky_il,[1,1,size(y{1},3)]).*repmat(Y,[1,1,size(y{1},3)])))...
                    ,DS_base,DS_str);
                Rec_p_h = transform(@(x) this.fftshiftn(fft2(this.fftshiftn(x,[1,2])),[1,2]),Rec_p);
                Rec_n_h = transform(@(x) this.fftshiftn(fft2(this.fftshiftn(x,[1,2])),[1,2]),Rec_n);
                Ind_h = this.spectrumCut([-kx_il,kx_il],[-ky_il,ky_il], ...
                    this.Structured.rho_a*ones(1,2*numel(this.Structured.theta)));
                Rec_sum = transform(@(x,y) sum(cat(3,x,y).*Ind_h,3),Rec_p_h,Rec_n_h);
                Ind_sum = sum(Ind_h,3);
                Ind_sum(Ind_sum==0) = 1;
                Rec = transform(@(x) x./Ind_sum,Rec_sum);
                DS = transform(@(x) fftshift(ifft2(fftshift(x))),Rec);
            catch
                Rec_p = ((DS_str{1}-repmat(DS_base,[1,1,size(DS_str{1},3)])) ...
                    +1i*(DS_str{2}-repmat(DS_base,[1,1,size(DS_str{2},3)]))).* ...
                    exp(-1i.*(reshape(kx_il,[1,1,size(DS_str{1},3)]).*repmat(X,[1,1,size(DS_str{1},3)]) ...
                    +reshape(ky_il,[1,1,size(DS_str{1},3)]).*repmat(Y,[1,1,size(DS_str{1},3)])));
                Rec_n = ((DS_str{1}-repmat(DS_base,[1,1,size(DS_str{1},3)])) ...
                    -1i*(DS_str{2}-repmat(DS_base,[1,1,size(DS_str{2},3)]))).* ...
                    exp(1i.*(reshape(kx_il,[1,1,size(DS_str{1},3)]).*repmat(X,[1,1,size(DS_str{1},3)]) ...
                    +reshape(ky_il,[1,1,size(DS_str{1},3)]).*repmat(Y,[1,1,size(DS_str{1},3)])));
                Rec_p_h = this.fftshiftn(fft2(this.fftshiftn(Rec_p,[1,2])),[1,2]);
                Rec_n_h = this.fftshiftn(fft2(this.fftshiftn(Rec_n,[1,2])),[1,2]);
                Ind_h = this.spectrumCut([-kx_il,kx_il],[-ky_il,ky_il], ...
                    this.Structured.rho_a*ones(1,2*numel(this.Structured.theta)));
                Rec_sum = sum(cat(3,Rec_p_h,Rec_n_h).*Ind_h,3);
                Ind_sum = sum(Ind_h,3);
                Ind_sum(Ind_sum==0) = 1;
                Rec = Rec_sum./Ind_sum;
                DS = fftshift(ifft2(fftshift(Rec)));
            end
        end

        function DS = HolographPic(this,DS,par)
        %HOLOGRAPHPIC - caculate holograph image
        %
        %   DS = HolographPic(PLM,DS)  returns datastore(image) through
        %   diffraction model, gets holograph image.
        %   DS = HolographPic(_,Name=Value)  returns datastore(image)
        %   through diffraction model by one or more name-value arguments.
        %   The paramters will not record in PLM.
        %
        %   Name - Value:
        %       z - Diffraction distance(m)
        %       pixelsize - pixel size(m)
        %       FWHM - half-width(m)
        %       lamda - wave length(m)
        %
        %   See also: PLMsimulate, PLMsimulate.addHolograph.
            arguments
                this 
                DS 
                par.z (1,:) = this.Holograph.z % m
                par.pixelsize (1,:) {mustBePositive} = this.Holograph.pixelsize % m
                par.FWHM (1,:) = this.Holograph.FWHM % m
                par.lamda (1,:) {mustBePositive} = this.Holograph.lamda % m
            end
            deltafx=1/this.Size(1)/par.pixelsize;
            deltafy=1/this.Size(2)/par.pixelsize;
            [xgrid,ygrid]=ndgrid(1:this.Size(1),1:this.Size(2));
            if par.FWHM == 0
                prop=exp(2*1i*pi*abs(par.z)*((1/par.lamda)^2- ...
                    ((xgrid-this.Size(1)/2-1).*deltafx).^2- ...
                    ((ygrid-this.Size(2)/2-1).*deltafy).^2).^0.5);
                try
                    prop_fft = transform(@(x) fftshift(fft2( ...
                        fftshift(x))),DS);
                    if par.z>0
                        DS = transform(@(x) fftshift(ifft2( ...
                            fftshift(x.*prop))),prop_fft);
                    else
                        DS = transform(@(x) fftshift(ifft2( ...
                            fftshift(x./prop))),prop_fft);
                    end
                catch
                    prop_fft = fftshift(fft2(fftshift(DS)));
                    if par.z>0
                        DS = fftshift(ifft2(fftshift(prop_fft.*prop)));
                    else
                        DS = fftshift(ifft2(fftshift(prop_fft./prop)));
                    end
                end
            else
                sigma = par.FWHM/2*sqrt(2*log(2));
                x = (par.lamda-3*sigma):10^(-9):(par.lamda+3*sigma);
                G = Gaussian((10^9)*x,(10^9)*par.lamda,(10^9)*sigma);
                for i = 1:numel(x)
                    prop=exp(2*1i*pi*abs(par.z)*((1/x(i))^2- ...
                        ((xgrid-this.Size(1)/2-1).*deltafx).^2- ...
                        ((ygrid-this.Size(2)/2-1).*deltafy).^2).^0.5);
                    try
                        prop_fft = transform(@(x) fftshift(fft2( ...
                            fftshift(x*G(i)))),DS);
                        if par.z>0
                            U{i} = transform(@(x) fftshift(ifft2( ...
                                fftshift(x.*prop))),prop_fft);
                        else
                            U{i} = transform(@(x) fftshift(ifft2( ...
                                fftshift(x./prop))),prop_fft);
                        end
                    catch
                        prop_fft = fftshift(fft2(fftshift(DS*G(i))));
                        if par.z>0
                            U{i} = fftshift(ifft2(fftshift(prop_fft.*prop)));
                        else
                            U{i} = fftshift(ifft2(fftshift(prop_fft./prop)));
                        end
                    end
                end
                try
                    DS = transform(@abs,U{1});
                    for i = 2:numel(U)
                        DS = transform(@(x,y) x+abs(y),DS,U{i});
                    end
                catch
                    DS = sum(abs(cat(3,U{:})),3);
                end
            end
        end

        %% Help Function

        function P = throwPoints(this,Points)
        %THROWPOINTS - throw points to background picture
        %
        %   I = throwPoints(PLM,P)  returns image generated with
        %   multi-points, P contains position of all points in picture
        %
        %   See also: PLMsimualte, PLMsimulate.Points,
        %   PLMsimulate.genPoints. 
            [x,y] = ndgrid(1:this.Size(1),1:this.Size(2));
            Points = mat2cell(Points,ones(1,height(Points)),width(Points));
            P = cellfun(@(p) (x-p(1)).^2+(y-p(2)).^2<=p(3)^2,Points,'UniformOutput',false);
            P = double(sum(cat(3,P{:}),3)~=0);
        end
        
        function distance = point2Line1(~,a,x,y)
        %POINT2LINE1 - distance between point and line
        %
        %   D = point2Line1(a,x,y)  returns distance form point to line, a
        %   is coefficient of line, (x,y) is position of point.
        %
        %   See also: PLMsimualte, PLMsimulate.throwLines1.
            distance = abs(a(1)*x + a(2)*y + a(3)) ./ sqrt(a(1)^2 + a(2)^2);
        end

        function a = Line_pp2a(~,x1,x2,y1,y2)
        %LINE_PP2A - two points form of line to general form of line
        %
        %   a = Line_pp2a(x1,x2,y1,y2)  returns coefficien of line's
        %   general form, (x1,x2,y1,y2) is any 2 point in this line.
        %
        %   See also: PLMsimualte, PLMsimulate.throwLine1
            a(1) = y2-y1;
            a(2) = x1-x2;
            a(3) = y1*(x2-x1)-x1*(y2-y1);
        end

        function L = throwLines1(this,Lines)
        %THROWLINES1 - throw straight lines to background picture
        %
        %   L = throwLines1(PLM,P)  returns images of straight lines which
        %   defined by P contains 2 points' position.
        %
        %   See also: PLMsimualte, PLMsimulate.genLines1,
        %   PLMsimulate.point2Line1, PLMsimulate.Line_pp2a.
            [x,y] = ndgrid(1:this.Size(1),1:this.Size(2));
            Lines = mat2cell(Lines,ones(1,height(Lines)),width(Lines));
            R = cellfun(@(l) l(5),Lines,'UniformOutput',false);
            L = cellfun(@(l) this.point2Line1(this.Line_pp2a(l(1),l(2),l(3),l(4)), ...
                x,y),Lines,'UniformOutput',false);
            L = cellfun(@(l,r) l<r,L,R,'UniformOutput',false);
            L = double(sum(cat(3,L{:}),3)~=0);
        end

        function a = point2curve(this,pp)
        %POINT2CURVE - multi points to curve skeleton
        %
        %   I = point2curve(PLM,pp)  returns curve's skeleton image, pp
        %   contains points' position using to define curve.
        %
        %   See also: PLMsimualte, PLMsimulate.throwLines2,
        %   PLMsimualte.addLines2.
            map = this.plot2Img(pp(:,2),pp(:,1),zeros(this.Size));  
            if this.Lines.L2.ampNoise
                map = double(conv2(map,ones(1,this.Lines.L2.ampNoise+1),'same')~=0);
                w = round(rand(this.Size(1),1)*2*this.Lines.L2.ampNoise-this.Lines.L2.ampNoise);
                for i = -this.Lines.L2.ampNoise:this.Lines.L2.ampNoise
                    map(w==i,:) = circshift(map(w==i,:),i,2);
                end
            end
            a = bwskel(logical(map),"MinBranchLength",this.Lines.L2.minlengthSkeleton);            
        end

        function L = throwLines2(this,Lines,k)
        %THROWLINES2 - throw second lines(cytoskeleton) to background picture
        %
        %   L = throwLines2(PLM,P,k)  returns images of second lines which
        %   defined by P contains k points' position.
        %
        %   See also: PLMsimualte, PLMsimulate.genLines2,
        %   PLMsimulate.point2curve. 
            [x,y] = ndgrid(1:this.Size(1),1:this.Size(2));
            Lines = mat2cell(Lines,ones(1,height(Lines)),width(Lines));
            Spin = cellfun(@(s) s(2*k+2),Lines,'UniformOutput',false);
            Lines = cellfun(@(l) ...
                [(l(1)+(l(2*k+1)-1.5)*this.Size(1))*this.Lines.L2.rangeEnd-this.Size(1)/2, ...
                l(2:k-1),l(k);l(k+1)-this.Size(2),l(k+2:2*k-1),l(2*k)+this.Size(2)]',Lines,'UniformOutput',false);
            Lines = cellfun(@(l) [spline(l(:,2),l(:,1),1:this.Size(2)); ...
                1:this.Size(2)]',Lines,'UniformOutput',false);
            Lines = cellfun(@(l) this.point2curve(l),Lines,'UniformOutput',false); % distance
            [se_x,se_y] = meshgrid(-this.Lines.r:this.Lines.r,-this.Lines.r:this.Lines.r);
            se = se_x.^2+se_y.^2 <= this.Lines.r.^2;
            Lines = cellfun(@(l) imdilate(l,se),Lines,'UniformOutput',false);
            L = cellfun(@(l,s) imrotate(l,90*(s-1)),Lines,Spin,'UniformOutput',false);
            L = double(sum(cat(3,L{:}),3)~=0);
        end

        function I = plot2Img(this,x,y,I)
        %PLOT2IMG - transform function to line image
        %
        %   I = plot2Img(PLM,x,y)  returns image of curve which defined by
        %   (x,y) points.
        %   I = plot2Img(PLM,x,y,I)  returns image of curve which generated
        %   from image I.
        %
        %   See also: PLMsimualte, PLMsimulate.throwLines3,
        %   PLMsimulate.point2curve. 
            if nargin < 4
                I = zeros(ceil(max(x,[],'all')),ceil(max(y,[],'all')));
            end
            s = size(I);
            temp = this.clamp(y(1),mean(y(1:2)));
            if all(temp>0&temp<=s(2))&&x(1)>0&&x(1)<=s(1)
                I(x(1),temp(1):temp(2)) = 1;
            end
            for i = 2:numel(x)-1
                temp = this.clamp(mean(y(i-1:i)),mean(y(i:i+1)));
                if all(temp>0&temp<=s(2))&&x(i)>0&&x(i)<=s(1)
                    I(x(i),temp(1):temp(2)) = 1;
                end
            end
            temp = this.clamp(y(end-1),mean(y(end)));
            if all(temp>0&temp<=s(2))&&x(end)>0&&x(end)<=s(1)
                I(x(end),temp(1):temp(2)) = 1;
            end
            if nargin == 4
                I = I(1:s(1),1:s(2));
            end
        end
    
        function zone = clamp(~,x,y)
        %CLAMP - round out of the region
        %
        %   Z = clamp(x,y)  returns zone continuation from 2 edge (x,y).
        %
        %   See also: PLMsimualte, PLMsimulate.plot2Img.
            zone = [floor(min([x,y])),ceil(max([x,y]))];
        end

        function J = placement(~,I,S)
        %PLACEMENT - place image to area of size S
        %
        %   J = placement(I,S)  returns image J which places image I to
        %   size S zone.
        %
        %   See also: PLMsimualte, PLMsimulate.throwLines3.
            dertas = S - size(I);
            disLeft = [randi(dertas(1),1),randi(dertas(2),1)];
            disRight = dertas - disLeft;
            J = padarray(I,disLeft,0,'post');
            J = padarray(J,disRight,0,'pre');
        end

        function L = throwLines3(this,Lines)
        %THROWLINES3 - throw helix lines to background picture
        %
        %   L = throwLines3(PLM,P)  returns images of helix lines which
        %   defined by P contains line's length in first line, frequencys
        %   and amplitudes follow it.
        %
        %   See also: PLMsimualte, PLMsimulate.genLines3,
        %   PLMsimulate.plot2Img, PLMsimulate.placement.
            L = mat2cell(Lines(:,1),ones(height(Lines),1));
            L = cellfun(@(x) 1:x,L,'UniformOutput',false);
            T = mat2cell(Lines(:,2:end),ones(height(Lines),1));
            T = cellfun(@(x) reshape(x,[],2),T,'UniformOutput',false);
            T = cellfun(@(x) mat2cell(x,ones(height(x),1),width(x)),T,'UniformOutput',false);
            y = cellfun(@(t,x) cellfun(@(ti) ti(2)*sin(ti(1).*x+rand(1)),t,'UniformOutput',false) ...
                ,T,L,'UniformOutput',false);
            y = cellfun(@(x) sum(cat(1,x{:}),1),y,'UniformOutput',false);
            y = cellfun(@(x,y) this.plot2Img(x,y-min(y)+1),L,y,'UniformOutput',false);
            y = cellfun(@(x) bwskel(logical(x)),y,'UniformOutput',false);
            y = cellfun(@(x) imrotate(x,180*rand(1)),y,'UniformOutput',false);
            y = cellfun(@(x) this.placement(x,this.Size),y,'UniformOutput',false);
            [se_x,se_y] = meshgrid(-this.Lines.r:this.Lines.r,-this.Lines.r:this.Lines.r);
            se = se_x.^2+se_y.^2 <= this.Lines.r.^2;
            L = cellfun(@(l) imdilate(l,se),y,'UniformOutput',false);
            L = double(sum(cat(3,L{:}),3)~=0);
        end

        function L = throwLines4(this,Lines)
        %THROWLINES4 - throw voronoi lines to background picture
        %
        %   L = throwLines4(PLM,P) returns image of voronoi lines which
        %   define by P.
        %
        %   See also: PLMsimualte, PLMsimulate.genLines4.
            [vx,vy] = voronoi(Lines(:,1),Lines(:,2));
            L = zeros(this.Size);
            for i = 1:width(vx)
                L = insertShape(L,'Line',[vx(1,i),vy(1,i),vx(2,i),vy(2,i)], ...
                    'Color','white','LineWidth',2*this.Lines.r,'Opacity',1);
            end
            L = rgb2gray(L);
        end

        % function L = throwLines5(this,Lines)
        % %THROWLINES5 - 
        %     [x,y] = ndgrid(1:this.Size(1),1:this.Size(2));
        %     L = pdist2([x(:),y(:)],Lines);
        %     L = min(L,[],2);
        %     L = reshape(L,this.Size(1),this.Size(2));
        % end
        
        function X = fftshiftn(~,X,D)
        %FFTSHIFTN - apply fftshift to dim D
        %
        %   Y = fftshiftn(X,dims)  returns Y which apply fftshift in dims
        %   with input X.
        %
        %   See also: PLMsimualte, PLMsimulate.StructuredReconstruct.
            for i = 1:numel(D)
                X = fftshift(X,D(i));
            end
        end

        function hMask = spectrumCut(this,x0,y0,r0)
        %SPECTRUMCUT - cut range of spectrum
        %
        %   M = spectrumCut(PLM,x,y,r)  returns mask M defined by center
        %   (x,y) and radius r.
        %
        %   See also: PLMsimualte, PLMsimulate.StructuredReconstruct.
            [dX,dY] = ndgrid(-this.Size(1)/2:this.Size(1)/2-1, ...
                -this.Size(2)/2:this.Size(2)/2-1);
            dX = dX*2*pi/(this.Degenerate.dx*this.Size(1));
            dY = dY*2*pi/(this.Degenerate.dx*this.Size(2));
            for i = 1:numel(x0)
                hMask{i} = ((dX-x0(i)).^2+(dY-y0(i)).^2)<=r0(i)^2;
            end
            hMask = cat(3,hMask{:});
        end
        
        function y = Gaussian(~,x,mu,sigma)
        %GAUSSIAN - gaussian function
        %
        %   y = Gaussian(x,mu,sigma)  returns corresponding value of the
        %   gaussian function with average value mu and standard deviation
        %   sigma.
        %
        %   See also: PLMsimualte, PLMsimualte.HolographPic
            y = (1/(sqrt(2*pi)*sigma))*exp(-(x-mu).^2/(2*sigma^2));
        end
    end
    
end
