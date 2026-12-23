## Create SSH key on your PC and add your server<h1/><a/>
This variant close problem ssh bruteforce and very security
# Step 1, Update system
Write in terminal on your Linux and your server<br>
this command or copy and paste
```Bash
sudo apt update && sudo apt upgrade -y
```
# Step 1, Create ssh key on your PC
Create key:
```Bash
ssh-keygen -t ed25519
```
Terminal will write adout creating password, you can will write password or press Enter and off password.

(*Priority create password*)
# Step 2, Copy key
Open files in hidden folder .ssh:
```Bash
ls -la && cd .ssh
```
And next see public key in file:
```Bash
cat id_ed25519.pub
```
You need copy contents key in command cat id_ed25519.pub<br>
(Command copy on linux Ctrl+Shift+C, paste Ctrl+V)
# Step 3, install nano (easy text redactor)
Install utility:
```Bash
sudo apt install nano -y
```
File save = ctrl+O, Exit file = ctrl+X
# Step 4, add key on server and check
Add public key on server in the file to folder .ssh<br>
Going to folder and open configuration file<br>
(~ = Home directory)
```Bash
nano ~/.ssh/authorized_keys
```
And you need paste public key in file and save (Ctrl+O > Enter > Ctrl+x)<br>
Try to log in with an SSH key without turning off the password
# Step 5, Close password in server
Open file ssh configuration
```Bash
sudo nano /etc/ssh