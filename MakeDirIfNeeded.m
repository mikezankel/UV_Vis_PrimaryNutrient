function MakeDirIfNeeded(path)
% MakeDirIfNeeded This simple upgrade to mkdir checks if the directory
% exists before trying to create it
    if ~isfolder(path)
        mkdir(path);
    end
end