% Create a class to contain all the results data from a measuremnetn
% taken using the UV-Vis
classdef ResultSet
    properties
        noisyData % this is the raw data
        cleanedData % this is the data after applying the deafult wdenoise function
        model % the LSRL model applied for each wavelength
        hasFit % A flag for if the model was applied, this will be false for nutrient solution samples
        concentrations % the concentration data in PPM
        relevantData % Flags for when the data is linear enough when being fit to believe this wavelength is sensitive to the concentration of the element in question
        wavelengths % The set of measured wavelengths
    end
    methods
        function obj = ResultSet(wavelengths, raw, data, mdls, hasFit, concentrations)
            % ResultSet -This constructor is used to create a result set.
            %  This is used by the runner and does not compute anything on
            %  its own.
            obj.noisyData = raw;
            obj.cleanedData = data;            
            obj.concentrations = concentrations;
            obj.hasFit = hasFit;
            relevantData = dictionary(); 
            if ~isempty(mdls)
                for index = 1:length(wavelengths)
                    if hasFit(index)
                        relevantData = insert(relevantData, wavelengths(index), mdls{index});
                    end    
                end
            end
            obj.model = mdls;
            obj.relevantData = relevantData; 
            obj.wavelengths = wavelengths
        end
        
        function plotModel(obj, fig, con)
            % This function creates plots using the model fit based on the
            % requested target concentration, if a figure handle or a
            % concentration are missing default values will be applied (a
            % new figure and 100PPM respectively)
            if nargin < 2
                fig = figure();
            else
                figure(fig);
                hold on
            end
            if nargin < 3
                con = 100;
            end
            res=zeros(1,length(obj.wavelengths));
            for index2 = 1:length(obj.wavelengths)
                if obj.hasFit(index2)
                    res(index2) = predict(obj.model{index2}, con);
                else
                    res(index2) = obj.model{index2};
                end
            end
            plot(obj.wavelengths, res)
        end
        
        function x = GetIndex(obj, wavelength)
            % GetIndex - This helper function gets the associated index for
            % a given wavelength in case not all measurements used the same
            % settings for min and max. It still assumes 0.1 nm step sizes
            x = int32((obj.wavelengths(1)-wavelength) * 10 + 1);
        end
        % 
        % function x = GetAlt0(obj, wavelength, element, noisy)
        %     %
        %     if nargin<4
        %         noisy = true;
        %     end
        %     index = int32(obj.GetIndex(wavelength));
        %     mdl = obj.model{index};
        %     if isnumeric(mdl)
        %         warning(sprintf('The wavelength(%1.1f) is not linear for this data', wavelength))
        %         x = mdl;
        %     else
        %         x = mdl.Coefficients.Estimate(1);
        %     end
        %     x = x * obj.GetScalar(element);
        % end
        
        function x = GetScalar(obj, element)
            conKeys = keys(obj.concentrations);
            if element == conKeys(1)
                x = 1.0;
            else
                con = obj.concentrations(conKeys(1));
                con = con{1};
                target = obj.concentrations(element);
                target = target{1};
                x = target(2)/con(2);
            end
        end
        
        function con = GetConcentrations(obj, element)
            con = obj.concentrations(element);
            con = con{1};
        end

        function data = GetData(obj, wavelength, noisy)
        %GetData  Fetches the correct row in the table. 
            if nargin<3
                noisy = true;
            end
            if noisy
                dataLocal = obj.noisyData;
            else
                dataLocal = obj.cleanedData;
            end
            data = dataLocal(obj.GetIndex(wavelength),:);
        end
        
        function x = Prediction(obj, wavelength, concnetration, element)
            index = int32(obj.GetIndex(wavelength));
            mdl = obj.model{index};
            if isnumeric(mdl)
                warning('This substance is nonlinear at wavelength %1.0f', wavelength)
                x = mdl; % Return the numeric model directly
            else
                x = predict(mdl, concnetration * obj.GetScalar(element)); % Predict using the model and concentration
            end
        end

        function x = PredictionBeers(obj, wavelength, concnetration, element)
            index = int32(obj.GetIndex(wavelength));
            mdl = obj.model{index};
            if isnumeric(mdl)
                warning('This substance is nonlinear at wavelength %1.1f', wavelength)
                x = 0.0; % Return the numeric model directly
            else
                x = mdl.Coefficients.Estimate(2) * concnetration * obj.GetScalar(element); % Predict using the model and concentration
                mdl.Coefficients.Estimate(2)
            end
        end

    end
end