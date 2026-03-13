$TOMCAT_DIR="C:\TomcatTemp\apache-tomcat-9.0.83"
$PROJECT_DIR="d:\Madhu Education\B Tech\2nd year\IndianJudiciaryCaseManagement"
$WEBAPP_DIR="$TOMCAT_DIR\webapps\ROOT"

# 1. Clean up default Tomcat ROOT
Remove-Item -Recurse -Force "$TOMCAT_DIR\webapps\ROOT" -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force "$WEBAPP_DIR" | Out-Null

# 2. Copy WebContent to Tomcat ROOT
Copy-Item -Path "$PROJECT_DIR\WebContent\*" -Destination "$WEBAPP_DIR" -Recurse -Force

# 3. Create classes directory
New-Item -ItemType Directory -Force "$WEBAPP_DIR\WEB-INF\classes" | Out-Null

# 4. Compile Java files
$CP = "$TOMCAT_DIR\lib\servlet-api.jar;$PROJECT_DIR\WebContent\WEB-INF\lib\mongo-java-driver-3.12.14.jar;$PROJECT_DIR\WebContent\WEB-INF\lib\twilio-9.14.0-jar-with-dependencies.jar"
$JAVA_FILES = Get-ChildItem -Path "$PROJECT_DIR\src" -Recurse -Filter "*.java" | Select-Object -ExpandProperty FullName
javac -cp $CP -d "$WEBAPP_DIR\WEB-INF\classes" $JAVA_FILES

if ($LASTEXITCODE -ne 0) {
    Write-Host "Compilation failed."
    exit 1
} else {
    Write-Host "Compilation successful."
}

# 5. Start Tomcat
# We launch mongod just in case, suppress errors if it's already running or not in PATH
Start-Process -NoNewWindow mongod -ErrorAction SilentlyContinue

Write-Host "Starting Tomcat..."
$env:CATALINA_HOME = $TOMCAT_DIR
$env:CATALINA_BASE = $TOMCAT_DIR

# Run Tomcat in the foreground so you can see logs and stop it with Ctrl+C
& "$TOMCAT_DIR\bin\catalina.bat" run
