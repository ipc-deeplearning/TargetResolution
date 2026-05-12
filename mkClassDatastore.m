datapath = './data/hologram/simulate1/data/D';
Input = imageDatastore('./data/hologram/simulate1/train/input');
dataSamples = getSamplesData(datapath,Input.Files);
Input = transform(Input,@(x) x(:,:,1));
type = dataSamples.R;
type = ceil(type/10);
Labels = categorical(type);
