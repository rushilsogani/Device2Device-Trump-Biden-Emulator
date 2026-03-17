# Trump + Biden Emulator

This project lets you run debate-style Biden and Trump chatbot notebooks that combine:

- Azure Speech-to-Text for live microphone input
- Azure OpenAI for response generation
- retrieval over local Biden and Trump documents
- StyleTTS2 voice synthesis for spoken replies

The main notebooks are:

- `Chatbots_Biden.ipynb`
- `Chatbots_Trump.ipynb`

## What is in this repo

- `Biden/`: Biden source documents used for retrieval
- `Trump/`: Trump source documents used for retrieval
- `Sound_model/StyleTTS2/`: local StyleTTS2 code and related assets
- `Sound_model/Prepare data.ipynb`: speech preprocessing notebook
- `Sound_model/Training Model.ipynb`: training/fine-tuning notebook
- `keys.example.py`: template for local Azure credentials

## What you need before running

### 1. WSL Ubuntu is recommended

This project was set up to run most smoothly in WSL Ubuntu.

Install system packages:

```bash
sudo apt-get update
sudo apt-get install -y espeak-ng portaudio19-dev ffmpeg alsa-utils
```

### 2. Create a Python environment

```bash
python3 -m venv .venv
source .venv/bin/activate
python3 -m pip install --upgrade pip
python3 -m pip install SoundFile torchaudio munch torch pydub pyyaml librosa nltk matplotlib accelerate transformers phonemizer einops einops-exts tqdm typing-extensions azure-cognitiveservices-speech openai tiktoken numpy pypdf scikit-learn scipy
python3 -m pip install git+https://github.com/resemble-ai/monotonic_align.git
```

If Azure Speech SDK gives you an OpenSSL compatibility error, you may need the older `libssl1.1` workaround used during development.

### 3. Add your Azure credentials

Create a local `keys.py` from `keys.example.py`:

```bash
cp keys.example.py keys.py
```

Then fill in your own:

- Azure OpenAI key
- Azure OpenAI endpoint
- Azure Speech key
- Azure Speech region

## Required model files

The full voice pipeline needs four checkpoint files that are not included directly in the lightweight repo setup.

After downloading them, place them at these exact paths:

- `epoch_2nd_00019.pth` -> `Sound_model/StyleTTS2/Models/BidenSpeech/epoch_2nd_00019.pth`
- `epoch_2nd_00014.pth` -> `Sound_model/StyleTTS2/Models/TrumpSpeech/epoch_2nd_00014.pth`
- `epochs_2nd_00020.pth` -> `Sound_model/StyleTTS2/Models/LibriTTS/epochs_2nd_00020.pth`
- `epoch_00080.pth` -> `Sound_model/StyleTTS2/Utils/ASR/epoch_00080.pth`

These files are needed for:

- the Biden voice model
- the Trump voice model
- the shared base StyleTTS2 pretrained model
- the ASR dependency referenced by the speaker configs

## How to run the project

### Option 1. Run the chatbot notebooks

1. Start Jupyter from the project folder inside WSL Ubuntu.
2. Open `Chatbots_Biden.ipynb` or `Chatbots_Trump.ipynb`.
3. Run the first code cell to load the imports and setup.
4. Make sure these paths exist before continuing:
   - `Biden/`
   - `Trump/`
   - `Sound_model/StyleTTS2/`
   - the four `.pth` files listed above
5. Run the remaining cells in order.

What the notebooks do:

- load the retrieval documents from `Biden/` and `Trump/`
- load the StyleTTS2 models
- use Azure Speech to listen
- use Azure OpenAI to generate responses
- synthesize spoken output for the selected persona

### Option 2. Work on the speech pipeline

If you want to understand or rebuild the voice side of the project, use:

- `Sound_model/Prepare data.ipynb`
- `Sound_model/Training Model.ipynb`

These notebooks cover preprocessing and fine-tuning for the speech models.

## Notes

- Audio playback is done with `aplay`, with `ffplay` as fallback.
- You need working microphone and audio access inside WSL for live speech interaction.
- The chatbot notebooks rely on Azure services, so valid credentials are required.
- The retrieval component uses the local document folders in this repo.

## Troubleshooting

If the notebooks fail while loading models:

- check that all four `.pth` files are in the exact paths listed above
- check that `keys.py` exists and contains valid Azure credentials
- check that `Sound_model/StyleTTS2/` is present

If the notebooks fail during speech input or playback:

- verify microphone access inside WSL
- verify `alsa-utils` and `ffmpeg` are installed
- verify Azure Speech credentials and region are correct
