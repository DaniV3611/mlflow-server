import mlflow
import pandas as pd
from sklearn import datasets
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score

mlflow.set_tracking_uri("http://ec2-13-222-14-36.compute-1.amazonaws.com:5000")

mlflow.set_experiment('Laboratorio - Titanic')


uri = 'runs:/c6a41c13921843b882ee502ac2ef5d3b/model'

# Load the model back for predictions as a generic Python Function model
loaded_model = mlflow.pyfunc.load_model(uri)

# predictions = loaded_model.predict({})

