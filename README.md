# Your First Day on AWS

Launch your first EC2 server and host a website on it.

Hands-on workshop by [CloudAdhar](https://www.youtube.com/@cloudadhar) with the AWS Student Builder Group, Indira College of Engineering & Management, Pune. 29 December 2026.

## What you need

- A laptop with a browser
- An AWS account you can sign in to

## What is in this repo

| File | What it does |
|---|---|
| `user-data.sh` | Sets up the server automatically the first time it starts |
| `website/` | The website your server will host |

## Part 1: Launch the server

1. Sign in to the AWS Console and choose the **Asia Pacific (Mumbai) ap-south-1** Region at the top right.
2. Search for **EC2**, open it, and choose **Launch instance**.
3. Fill in the form:

| Setting | Value |
|---|---|
| Name | `my-first-server` |
| AMI | Amazon Linux 2023 |
| Instance type | One marked **Free tier eligible**, such as `t3.micro` |
| Key pair | **Proceed without a key pair** |
| Auto-assign public IP | Enable |
| Security group | Create a new one |
| SSH (port 22) | Allow, from **Anywhere** (for this lab only) |
| HTTP (port 80) | Allow, from **Anywhere** (tick "Allow HTTP traffic from the internet") |

4. Open **Advanced details** and scroll down to **User data**.
5. Copy everything in [`user-data.sh`](user-data.sh), paste it in, and change `Your Name` to your own name:

   ```bash
   STUDENT_NAME="Your Name"
   ```

6. Choose **Launch instance**.

## Part 2: Open your website

1. Go to **Instances** and select `my-first-server`.
2. Wait until its state is **Running**, then give it 2 to 3 more minutes to finish the setup.
3. Copy the **Public IPv4 address** and open it in a new tab with `http://` in front:

   ```
   http://YOUR-PUBLIC-IP
   ```

You should see your name and your server's details. Share the link with a friend!

## Part 3: Change your website

1. Select the instance, then choose **Connect > EC2 Instance Connect > Connect**.
2. Open the page in an editor:

   ```bash
   sudo nano /var/www/html/index.html
   ```

3. Find **About me** and write your own text. Press `Ctrl+O`, `Enter` to save and `Ctrl+X` to exit.
4. Refresh your browser.

To change the colour, edit `--main` at the top of `/var/www/html/style.css`.

## If something goes wrong

| Problem | Fix |
|---|---|
| Page keeps loading, then times out | Check that the security group allows HTTP, port 80, from `0.0.0.0/0` |
| "Connection refused" | Setup is still running. Wait 2 minutes and refresh |
| Browser shows a security or HTTPS error | Type `http://` yourself, not `https://` |
| Page works for others but not for you | Your Wi-Fi may be blocking it. Try a mobile hotspot |
| EC2 Instance Connect fails | Check that SSH, port 22, is allowed from Anywhere |
| Page says the website could not be downloaded | Check `REPO_URL`, then launch a new instance |
| You forgot to change your name | Run `sudo nano /var/www/html/server-info.json` and edit it |

To see what the setup script did, connect to the server and run:

```bash
sudo cat /var/log/user-data.log
```

User data runs only on the **first** start. If you change the script, launch a new instance.

## Clean up (do not skip this)

A running server uses up your free credits or costs money.

1. Go to **EC2 > Instances** and select `my-first-server`.
2. Choose **Instance state > Terminate (delete) instance** and confirm.
3. Check that the state becomes **Terminated**.

## Try this next

Fork this repo, edit the `website` folder, set `REPO_URL` in `user-data.sh` to your fork, and launch a new server. It will host your version.
