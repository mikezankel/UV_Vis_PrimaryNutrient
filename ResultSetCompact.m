classdef ResultSetCompact
    properties
        noisyData
        cleanedData
        model
        hasFit
        concentrations
        relevantData
        wavelengths
    end
    methods
        function obj = ResultSetCompact(wavelengths, noisyData, cleanedData, concentrations)
            % Simple constructor
            obj.noisyData = noisyData;
            obj.cleanedData = cleanedData;            
            obj.concentrations = concentrations;
            obj.wavelengths = wavelengths;
        end
        
        function x = GetIndex(obj, wavelength)
            % Solve for the index since it is an ordered set and this is
            % much faster than searching. It still assumes that wavelengths
            % were measured in 0.1 nm steps, but will handle if there are
            % different scan ranges
            x = int32((obj.wavelengths(1)-wavelength) * 10 + 1);
        end      
        
        function con = GetConcentrations(obj, element)
            % Due to some admittedly sloppy coding this indexing mechanism
            % is required to retrieve the concentrations whch are stored as
            % a list within a cell to prevent sizing mismatch issues. 
            con = obj.concentrations(element);
            con = con{1};
        end
        
        % function x = GetScalar(obj, elementFrom, elementTo)
        %     con = obj.concentrations(elementFrom);
        %     con = con{1};
        %     target = obj.concentrations(elementTo);
        %     target = target{1};
        %     x = target(2)/con(2);
        % end

        function data = GetData(obj, wavelength, noisy)
            % GetData  Fetches the correct row in the table. The default is
            %   to select the noisy values unless otherwise specified.
            %   wavelength, must be specified. 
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
    end
end