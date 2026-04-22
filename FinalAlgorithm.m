%% Clean screen and plots to make it easier to read
clc
close all
%% Confiugre Default Parameters
roundingLevel = 2; %number of Sig Figs (P will be reduced by one since it is an order of magnitude smalelr and will be noisier using the same scale
desired_LLW = 4; % Target Line Width
desired_FS = 22; % Target Font Size
outfile = "results.xlsx";

%Set the wavelengths of interest
N_Wavelength = 234.4;
K_Wavelength = 190.6;
P_Wavelength = 235.9;
Ca_Wavelength = 301;

%% Define sampleset information
%Should be an array of tuples which containg cell where  it is comma
%separated for defining the reference sample, the list of all samples to be
%compared and the wavelength at which to measure nitrogen
sampleset = [{"H1",["H1","H2","H1A","H2A", "H1M","H2M","H1AM","H2AM", "H1D","H2D","H1AD","H2AD"]}
    {"H1M",["H1","H2","H1A","H2A", "H1M","H2M","H1AM","H2AM", "H1D","H2D","H1AD","H2AD"]}
    {"H1D",["H1","H2","H1A","H2A", "H1M","H2M","H1AM","H2AM", "H1D","H2D","H1AD","H2AD"]}
    {"TG0",["TG0","TG1","TG3","TG5","TG7", "RT1"]}];

%% Settings and Restore Information
% Get Settings current values and then set the ones we want.

% Get Current Line Weight, then change to desired
default_LLW = get(groot, 'defaultLineLineWidth');
set(groot, 'defaultLineLineWidth', desired_LLW);
default_AFS = get(groot, 'defaultAxesFontSize');
default_TFS = get(groot, 'defaultTextFontSize');
default_LFS = get(groot, 'defaultLegendFontSize');
default_TFM = get(groot, 'defaultTextFontSizeMode');
default_LFM = get(groot, 'defaultLegendFontSizeMode');
set(groot, ...
    'defaultAxesFontSize',desired_FS, ...
    'defaultTextFontSize',desired_FS, ...
    'defaultTextFontSizeMode','manual', ...
    'defaultLegendFontSize',desired_FS, ...
    'defaultLegendFontSizeMode','manual' ...
    )

%% Setup by importing raw data
if ~exist('con_Table','var')
    LoadSamples %Load in the sample date
end


if ~exist('mm10ResultsCompact','var')
    ProcessRawDataRunnerFast %Load in the raw data
end

%% Plot the linear fit functions
%%% Plotting the linear fit functions allows for the operator to examine
%%% the linear relationship and make a subjective evaluation on the
%%% goodness of fit for the traditional Bouguer-Beer-Lambert Law
N_2344F = ModelHelper("KNO_3", "N", N_Wavelength, mm10ResultsCompact);
P_2344F = ModelHelper("KH_2PO_4", "P", N_Wavelength, mm10ResultsCompact);
N_2359F = ModelHelper("KNO_3", "N", P_Wavelength, mm10ResultsCompact);
P_2359F = ModelHelper("KH_2PO_4", "P", P_Wavelength, mm10ResultsCompact);
N_1906F = ModelHelper("Ca(NO_3)_2", "N", K_Wavelength, mm10ResultsCompact);
K_1906F = ModelHelper("KH_2PO_4", "K", K_Wavelength, mm10ResultsCompact);
N_3010F = ModelHelper("KNO_3", "N", Ca_Wavelength, mm10ResultsCompact);
Ca_3010F = ModelHelper("Ca(NO_3)_2", "Ca", Ca_Wavelength, mm10ResultsCompact);

for sampleSetIndex = 1:4
    %disp("##################################################")
    refSampleTag = sampleset{sampleSetIndex,1}; %Get the reference sample tag
    refSample = sample_data(refSampleTag); %Use the undiluted sample as a reference

    %Configure the output table
    sampleTags = sampleset{sampleSetIndex,2};
    resSize = [length(sampleTags) + 1,19];    
    resCols = {'Sample',... 
        'S0', 'St', ...
        'N0', 'Nt', 'N1', 'Np', ...
        'K0', 'Kt', 'K1', 'Kp', ...
        'P0', 'Pt', 'P1','Pp', ...
        'Ca0', 'Cat', 'Ca1', 'Cap'};
    resTypes = {'string', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double', 'double'};
    numSamples = length(sampleTags);
    results = table('Size',resSize,'VariableNames',resCols,'VariableTypes',resTypes);

    %% Calibration
    N0 = con_Table{refSampleTag,"N"};
    K0 = con_Table{refSampleTag,"K"};
    P0 = con_Table{refSampleTag,"P"};
    Ca0 = con_Table{refSampleTag,"Ca"};

    % Use the fits to create an expected value, this is for the later
    % weighting function
    N_2344 = predict(N_2344F,N0);
    P_2344 = predict(P_2344F,P0);
    P_2359 = predict(P_2359F,P0);
    N_2359 = predict(N_2359F, N0);
    N_1906 = predict(N_1906F, N0);
    K_1906 = predict(K_1906F, K0);    
    N_3010 = predict(N_3010F, N0);
    Ca_3010 = predict(Ca_3010F, Ca0);

    % Alocate variables to be sued to compute the standard deviations
    N_std = 0;
    Ca_std = 0;
    K_std = 0;
    P_std = 0;

    %Set the sample of interest
    for sampleIndex = 1:numSamples
        sampleTag = sampleTags(sampleIndex);
        sample = sample_data(sampleTag);

        %% Compute the measured values
        %%% Extract the intiial and sample values, and apply one more than
        %%% the rounding value to the intial values. The targets will be
        %%% rounded later, but this makes the estiamtes less noisy. Not to
        %%% mention this is already exceeds the significant digits the
        %%% scale used to compute these values can provide.
        N0 = round(con_Table{refSampleTag,"N"}, roundingLevel + 1,"significant");
        K0 = round(con_Table{refSampleTag,"K"}, roundingLevel + 1,"significant");
        P0 = round(con_Table{refSampleTag,"P"}, roundingLevel + 1,"significant");
        Ca0 = round(con_Table{refSampleTag,"Ca"}, roundingLevel + 1,"significant");
        Nt = con_Table{sampleTag,"N"};
        Kt = con_Table{sampleTag,"K"};
        Pt = con_Table{sampleTag,"P"};
        Cat = con_Table{sampleTag,"Ca"};

        %%% N
        A_s = median(sample.GetData(N_Wavelength, true));
        A_ref = median(refSample.GetData(N_Wavelength, true));
        PC1 = (A_s)/A_ref;
        N1 =  max(N0 * (PC1),0);

        %%% P
        % weight_s =  P_2359/((N_2359)+P_2359);
        % weight_ref =  P_2359/((predict(N_2359F,N1))+P_2359);
        weight_ref =  (N_2359)+P_2359;
        weight_s =  predict(N_2359F,N1)+P_2359;
        A_s = (median(sample.GetData(P_Wavelength, true)) * weight_s);
        A_ref = (median(refSample.GetData(P_Wavelength, true)) * weight_ref) ;
        PC1 = (A_s)/A_ref;
        P1 =  max(P0 * (PC1),0);

        %%% Ca
        % Because of the overlap in nitrogen add the adjusted nitrogen
        % amount to the numerator, this admittedly can be simplied as 1 
        % N_3010s = predict(N_3010F, N1);
        % weight_ref =  (Ca_3010+N_3010)/(N_3010+Ca_3010);
        % weight_s =  (Ca_3010+N_3010s)/(N_3010s+Ca_3010);
        A_s = median(sample.GetData(Ca_Wavelength, true));
        A_ref = median(refSample.GetData(Ca_Wavelength, true));
        PC1 = (A_s)/A_ref;
        Ca1 =  max(Ca0 * (PC1),0);

        %%% K
        % weight_s = K_1906/(N_1906 + K_1906 );
        % weight_ref = K_1906/(predict(N_1906F, N1) + K_1906);
        weight_ref = (N_1906 + K_1906);
        weight_s = (predict(N_1906F, N1) + K_1906);
        A_s = median(sample.GetData(Ca_Wavelength, true)) * weight_s;
        A_ref = median(refSample.GetData(Ca_Wavelength, true)) * weight_ref;
        PC1 = (A_s)/A_ref;
        K1 =  max(K0 * (PC1),0);
        
        %%% Apply significant digits
        Ca1 = round(Ca1, roundingLevel,"significant");
        N1 = round(N1, roundingLevel,"significant");
        P1 = round(P1, roundingLevel,"significant");
        K1 = round(K1, roundingLevel,"significant");
        Ca0 = round(Ca0, roundingLevel,"significant");
        N0 = round(N0, roundingLevel,"significant");
        P0 = round(P0, roundingLevel,"significant");
        K0 = round(K0, roundingLevel,"significant");
        Cat = round(Cat, roundingLevel,"significant");
        Nt = round(Nt, roundingLevel,"significant");
        Pt = round(Pt, roundingLevel,"significant");
        Kt = round(Kt, roundingLevel,"significant");

        %%% Compute Error and Standard Deviation
        N_err = (N1 - Nt);
        N_p = round(100 * N_err/Nt, roundingLevel,"significant");
        N_std = N_std + N_err^2;

        P_err = (P1 - Pt);
        P_p = round(100 * P_err/Pt, roundingLevel,"significant");
        P_std = P_std + P_err^2;

        K_err = (K1-Kt);
        K_p = round(100 * K_err/Kt, roundingLevel,"significant");
        K_std = K_std + K_err^2;

        Ca_err = (Ca1-Cat);
        Ca_p = round(100 * Ca_err/Cat, roundingLevel,"significant");
        Ca_std = Ca_std + Ca_err^2;

        %%% Assemble Resutls Table
        %Note assigning using column names allows for easier coluimn
        %reordering
        results.Sample(sampleIndex) = cellstr(sampleTags(sampleIndex));
        results.N0(sampleIndex) = N0;
        results.K0(sampleIndex) = K0;
        results.P0(sampleIndex) = P0;
        results.Ca0(sampleIndex) = Ca0;
        results.S0(sampleIndex) = round(con_Table{refSampleTag,"S"},roundingLevel,"significant");
        results.Nt(sampleIndex) = Nt;
        results.Kt(sampleIndex) = Kt;
        results.Pt(sampleIndex) = Pt;
        results.Cat(sampleIndex) = Cat;
        results.St(sampleIndex) = round(con_Table{sampleTag,"S"},roundingLevel,"significant");
        results.N1(sampleIndex) = N1;
        results.K1(sampleIndex) = K1;
        results.P1(sampleIndex) = P1;
        results.Ca1(sampleIndex) = Ca1;
        results.Np(sampleIndex) = N_p;
        results.Kp(sampleIndex) = K_p;
        results.Pp(sampleIndex) = P_p;
        results.Cap(sampleIndex) = Ca_p;
    end
    results.N1(sampleIndex + 1) = round(sqrt(N_std/numSamples-1), roundingLevel, "significant");
    results.P1(sampleIndex + 1) = round(sqrt(P_std/numSamples-1), roundingLevel, "significant");
    results.K1(sampleIndex + 1) = round(sqrt(K_std/numSamples-1), roundingLevel, "significant");
    results.Ca1(sampleIndex + 1) = round(sqrt(Ca_std/numSamples-1), roundingLevel, "significant");
    results.Sample(sampleIndex + 1) = {"StdDev"};
    % Display and output to outfile
    results
    writetable(results,outfile,'Sheet',refSampleTag);
end

%% Cleanup
set(groot, 'defaultLineLineWidth', default_LLW)
set(groot, ...
    'defaultAxesFontSize',default_AFS, ...
    'defaultTextFontSize',default_TFS, ...
    'defaultTextFontSizeMode',default_TFM, ...
    'defaultLegendFontSize',default_LFS, ...
    'defaultLegendFontSizeMode',default_LFM ...
    )

function fit = ModelHelper(compound, element, wavelength, mm10ResultsCompact)
% ModelHelper - This function serves to make and fit the plots needed to
% perform the measurement calculations

    %Extract the data from the result set
    x = mm10ResultsCompact(compound).GetConcentrations(element);
    y = mm10ResultsCompact(compound).GetData(wavelength, true);
    %Perform the fit
    fit = fitlm(x',y);
    %plot the model and apply appropriate labels
    f = figure();
    hold on
    plot(fit)
    title_Str = (sprintf('%s at Wavelength %1.1f nm', element, wavelength));
    hold off
    title(title_Str)
    xlabel('Concenrtation (ppm)')
    ylabel('Absorbance')
    %save the plot
    exportgraphics(f, fullfile('.\images', strcat(title_Str,'.emf')), 'ContentType', 'vector');
    return 
end