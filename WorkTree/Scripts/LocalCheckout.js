// Local checkout using ActiveX (IE/Edge IE Mode only)
function checkoutUsingActiveX(repoUrl, destinationPath, repoType) {
    try {
        // Check if ActiveX is available
        if (window.ActiveXObject || "ActiveXObject" in window) {
            var shell = new ActiveXObject("WScript.Shell");
            
            // Create parent directory
            var parentDir = destinationPath.substring(0, destinationPath.lastIndexOf("\\"));
            shell.Run('cmd /c mkdir "' + parentDir + '"', 0, true);
            
            // Run checkout command
            var command;
            if (repoType === 'git') {
                command = 'cmd /k git clone "' + repoUrl + '" "' + destinationPath + '"';
            } else {
                command = 'cmd /k svn checkout "' + repoUrl + '" "' + destinationPath + '"';
            }
            
            shell.Run(command, 1, false);
            return true;
        }
        return false;
    } catch (e) {
        console.error("ActiveX error:", e);
        return false;
    }
}

// Alternative: Download and execute batch file
function downloadBatchFile(repoUrl, destinationPath, repoType) {
    var commands = [];
    
    // Create directory
    var parentDir = destinationPath.substring(0, destinationPath.lastIndexOf("\\"));
    commands.push('mkdir "' + parentDir + '" 2>nul');
    
    // Add checkout command
    if (repoType === 'git') {
        commands.push('git clone "' + repoUrl + '" "' + destinationPath + '"');
    } else {
        commands.push('svn checkout "' + repoUrl + '" "' + destinationPath + '"');
    }
    
    commands.push('pause');
    
    // Create batch file content
    var batchContent = commands.join('\r\n');
    
    // Create blob and download
    var blob = new Blob([batchContent], { type: 'application/x-bat' });
    var url = window.URL.createObjectURL(blob);
    var a = document.createElement('a');
    a.href = url;
    a.download = repoType + '_checkout.bat';
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    window.URL.revokeObjectURL(url);
}